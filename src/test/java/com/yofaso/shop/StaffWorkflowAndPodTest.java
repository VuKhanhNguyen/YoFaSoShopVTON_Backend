package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.ai.AiClient;
import com.yofaso.shop.ai.MediaService;
import com.yofaso.shop.ai.R2Storage;
import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Idempotency;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.common.RuntimeState;
import com.yofaso.shop.common.VietnameseLabels;
import com.yofaso.shop.notification.NotificationService;
import com.yofaso.shop.order.InventoryService;
import com.yofaso.shop.order.OrderController;
import com.yofaso.shop.order.OrderService;
import com.yofaso.shop.order.StaffController;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.mockito.ArgumentCaptor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.password.PasswordEncoder;
import tools.jackson.databind.json.JsonMapper;

/**
 * Bộ kiểm thử tự động toàn diện cho chuỗi nghiệp vụ Nhân viên (Shipper, Kho, Thu ngân POS, Admin)
 * và lưu trữ / phân quyền ảnh bằng chứng giao hàng (POD) trên R2 Private Bucket.
 */
class StaffWorkflowAndPodTest {

  @TempDir Path tempDir;

  private static Authentication auth(String userId, String role) {
    return new UsernamePasswordAuthenticationToken(
        userId, null, List.of(new SimpleGrantedAuthority(role)));
  }

  private static byte[] samplePng() throws Exception {
    var bi = new BufferedImage(320, 240, BufferedImage.TYPE_INT_RGB);
    var out = new ByteArrayOutputStream();
    ImageIO.write(bi, "png", out);
    return out.toByteArray();
  }

  @Test
  void podImageSaveReadDeleteAndR2KeyValidation() throws Exception {
    var mapper = JsonMapper.builder().build();
    try (var runtime = new RuntimeState(tempDir.resolve("rt1").toString(), mapper)) {
      Db db = mock(Db.class);
      when(db.runtime()).thenReturn(runtime);
      R2Storage r2 = mock(R2Storage.class);
      when(r2.isConfigured()).thenReturn(true);
      MediaService media =
          new MediaService(tempDir.resolve("media1").toString(), db, mock(AiClient.class), r2, "");

      byte[] png = samplePng();
      String key = media.savePodImage("DH00000026", png);
      assertTrue(key.matches("pod/DH00000026/[A-Za-z0-9_\\-]+\\.png"), "Unexpected POD key: " + key);
      verify(r2).upload(eq(key), any(byte[].class));

      byte[] readBack = media.readPodImage(key);
      assertNotNull(readBack);
      assertTrue(readBack.length > 0);

      media.deletePodImage(key);
      verify(r2).delete(key);
    }
  }

  @Test
  void podPhotoEndpointEnforcesStrictThreeRoleRbac() throws Exception {
    Db db = mock(Db.class);
    MediaService media = mock(MediaService.class);
    byte[] png = samplePng();
    when(media.readPodImage("pod/DH00000026/pod_test.png")).thenReturn(png);

    Map<String, Object> orderRow = new LinkedHashMap<>();
    orderRow.put("MaNguoiDung", "ND00000001");
    orderRow.put("MaNguoiGiaoHang", "ND00000005");
    orderRow.put("AnhBangChungGiaoHang", "pod/DH00000026/pod_test.png");
    when(db.rows(contains("AnhBangChungGiaoHang FROM DonHang"), eq("DH00000026")))
        .thenReturn(List.of(orderRow));

    StaffController controller =
        new StaffController(
            db,
            mock(OrderService.class),
            mock(InventoryService.class),
            mock(PasswordEncoder.class),
            mock(Idempotency.class),
            mock(NotificationService.class),
            media);

    // 1. Chính khách đặt đơn (Customer owner) -> 200 OK
    var custResp = controller.podPhoto("DH00000026", auth("ND00000001", "ROLE_CUSTOMER"));
    assertEquals(200, custResp.getStatusCode().value());
    assertArrayEquals(png, custResp.getBody());

    // 2. Khách hàng khác -> 404
    Problem otherCust =
        assertThrows(
            Problem.class,
            () -> controller.podPhoto("DH00000026", auth("ND00000099", "ROLE_CUSTOMER")));
    assertEquals(404, otherCust.status);

    // 3. Đúng Shipper giao đơn -> 200 OK
    var shipperResp = controller.podPhoto("DH00000026", auth("ND00000005", "ROLE_STAFF_SHIPPER"));
    assertEquals(200, shipperResp.getStatusCode().value());

    // 4. Shipper khác không phụ trách đơn -> 404
    Problem otherShipper =
        assertThrows(
            Problem.class,
            () -> controller.podPhoto("DH00000026", auth("ND00000006", "ROLE_STAFF_SHIPPER")));
    assertEquals(404, otherShipper.status);

    // 5. Nhân viên kho & Thu ngân POS -> 404 (chặn tuyệt đối)
    Problem warehouseEx =
        assertThrows(
            Problem.class,
            () -> controller.podPhoto("DH00000026", auth("ND00000004", "ROLE_STAFF_WAREHOUSE")));
    assertEquals(404, warehouseEx.status);

    Problem cashierEx =
        assertThrows(
            Problem.class,
            () -> controller.podPhoto("DH00000026", auth("ND00000003", "ROLE_STAFF_CASHIER")));
    assertEquals(404, cashierEx.status);

    // 6. Chủ shop Admin -> 200 OK
    var adminResp = controller.podPhoto("DH00000026", auth("ND00000000", "ROLE_SHOP_ADMIN"));
    assertEquals(200, adminResp.getStatusCode().value());
  }

  @Test
  void deliverOrderKeepsCodCollectAmountAndMarksDoorVietQr() throws Exception {
    var mapper = JsonMapper.builder().build();
    try (var runtime = new RuntimeState(tempDir.resolve("rt2").toString(), mapper)) {
      Db db = mock(Db.class);
      when(db.runtime()).thenReturn(runtime);
      OrderService orders = new OrderService(db, mock(InventoryService.class), mock(Idempotency.class));

      Map<String, Object> rawOrder = new LinkedHashMap<>();
      rawOrder.put("MaDonHang", "DH00000026");
      rawOrder.put("TrangThaiDonHang", "DANG_GIAO_HANG");
      rawOrder.put("MaNguoiGiaoHang", "ND00000005");
      rawOrder.put("PhuongThucThanhToan", "COD_TIEN_MAT_KHI_NHAN");
      rawOrder.put("SoTienThuHo", BigDecimal.valueOf(340_000));
      when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000026")))
          .thenReturn(rawOrder);

      Map<String, Object> summaryRow = new LinkedHashMap<>();
      summaryRow.put("orderId", "DH00000026");
      summaryRow.put("status", "HOAN_TAT");
      summaryRow.put("paymentMethod", "COD_TIEN_MAT_KHI_NHAN");
      summaryRow.put("collectAmount", BigDecimal.valueOf(340_000));
      summaryRow.put("discount", BigDecimal.ZERO);
      summaryRow.put("shippingFee", BigDecimal.valueOf(30_000));
      summaryRow.put("podKey", "pod/DH00000026/pod_1.png");
      when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000026")))
          .thenAnswer(inv -> new LinkedHashMap<>(summaryRow));
      when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000026")))
          .thenReturn(List.of());

      Map<String, Object> delivered =
          orders.deliverOrder(
              "DH00000026",
              "ND00000005",
              "pod/DH00000026/pod_1.png",
              "VIETQR_SHOP_TAI_CUA",
              "FT26333999");

      // Kiểm tra không có bất kỳ câu UPDATE nào ghi đè SoTienThuHo=0 khi giao thành công
      ArgumentCaptor<String> sqlCaptor = ArgumentCaptor.forClass(String.class);
      verify(db, atLeastOnce()).exec(sqlCaptor.capture(), any());
      for (String sql : sqlCaptor.getAllValues()) {
        assertFalse(sql.contains("SoTienThuHo=0"), "deliver must NOT zero out SoTienThuHo: " + sql);
      }
      verify(db)
          .exec(
              eq("UPDATE DonHang SET AnhBangChungGiaoHang=? WHERE MaDonHang=?"),
              eq("pod/DH00000026/pod_1.png"),
              eq("DH00000026"));

      assertEquals(true, delivered.get("hasPodPhoto"));
      assertEquals("/api/v1/orders/DH00000026/pod-photo", delivered.get("podPhotoUrl"));
      assertEquals(true, delivered.get("collectedViaVietQr"));
      assertEquals("VIETQR_SHOP_TAI_CUA", delivered.get("collectedMethod"));
      assertNotNull(runtime.findById("doorvietqr", "DH00000026"));
    }
  }

  @Test
  void posOrderCheckoutSavesVietQrTaiQuayWhenPaidViaQr() {
    Db db = mock(Db.class);
    InventoryService stock = mock(InventoryService.class);
    Idempotency keys = mock(Idempotency.class);
    when(keys.existing(anyString(), anyString(), anyString(), any())).thenReturn(null);
    when(keys.resourceId(anyString(), anyString(), anyString(), eq("DH"))).thenReturn("DH00000099");

    when(db.one(contains("FROM CaLamViecThuNgan"), eq("ND00000003")))
        .thenReturn(new LinkedHashMap<>(Map.of("MaCaLamViec", "CA000001")));

    Map<String, Object> variantRow = new LinkedHashMap<>();
    variantRow.put("MaBienThe", "BT00000001");
    variantRow.put("TenSanPham", "Áo Sơ Mi Lụa");
    variantRow.put("TenMau", "Trắng");
    variantRow.put("KichCo", "M");
    variantRow.put("TrangThaiSanPham", "DANG_KINH_DOANH");
    variantRow.put("TrangThai", "DANG_BAN");
    variantRow.put("GiaNiemYet", BigDecimal.valueOf(350_000));
    when(db.one(contains("FROM BienTheSanPham b JOIN SanPham p"), eq("BT00000001")))
        .thenReturn(variantRow);
    when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000099")))
        .thenReturn(
            new LinkedHashMap<>(
                Map.of(
                    "orderId", "DH00000099",
                    "status", "HOAN_TAT",
                    "paymentMethod", "VIETQR_TAI_QUAY",
                    "discount", BigDecimal.ZERO,
                    "shippingFee", BigDecimal.ZERO)));
    when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000099")))
        .thenReturn(List.of());

    OrderService orders = new OrderService(db, stock, keys);
    var checkout =
        new OrderController.Checkout(
            null,
            List.of(new OrderController.Item("BT00000001", 1)),
            null,
            null,
            BigDecimal.valueOf(350_000),
            "VIETQR",
            null);

    orders.create("ND00000003", "idem-pos-qr", checkout, true);

    verify(db)
        .exec(
            contains("INSERT INTO DonHang"),
            eq("DH00000099"),
            isNull(),
            eq("TAI_QUAY_POS"),
            eq("ND00000003"),
            isNull(),
            eq("Khách tại quầy"),
            eq("0000000000"),
            isNull(),
            any(),
            any(),
            eq("VIETQR_TAI_QUAY"),
            eq("DA_THANH_TOAN"),
            eq("HOAN_TAT"),
            any(),
            isNull(),
            isNull());
  }

  @Test
  void codSettlementDoubleSubmitGuardRejectUnlockAndPosShiftExpectedCashFormula() throws Exception {
    var mapper = JsonMapper.builder().build();
    try (var runtime = new RuntimeState(tempDir.resolve("rt3").toString(), mapper)) {
      Db db = mock(Db.class);
      when(db.runtime()).thenReturn(runtime);

      // DH00000002 khách đã quét VietQR tại cửa -> không tính vào tiền mặt Shipper phải nộp
      runtime.put(
          "doorvietqr",
          "DH00000002",
          RuntimeState.row("orderId", "DH00000002", "shipperId", "ND00000005"));

      List<Map<String, Object>> completedCod = new ArrayList<>();
      completedCod.add(
          new LinkedHashMap<>(
              Map.of(
                  "orderId", "DH00000001",
                  "recipientName", "Nguyễn Văn A",
                  "phone", "0905111222",
                  "address", "Đà Nẵng",
                  "collectAmount", BigDecimal.valueOf(340_000))));
      completedCod.add(
          new LinkedHashMap<>(
              Map.of(
                  "orderId", "DH00000002",
                  "recipientName", "Trần Thị B",
                  "phone", "0905333444",
                  "address", "Đà Nẵng",
                  "collectAmount", BigDecimal.valueOf(500_000))));

      when(db.rows(contains("AND PhuongThucThanhToan='COD_TIEN_MAT_KHI_NHAN' AND SoTienThuHo > 0"), eq("ND00000005")))
          .thenReturn(completedCod);
      when(db.rows(contains("AND d.TrangThaiDonHang='TRA_HANG'"), eq("ND00000005")))
          .thenReturn(List.of());
      when(db.one(contains("SELECT HoVaTen, SoDienThoai FROM NguoiDung"), eq("ND00000005")))
          .thenReturn(new LinkedHashMap<>(Map.of("HoVaTen", "Lê Giao Vận", "SoDienThoai", "0911222333")));
      when(db.one(contains("SELECT HoVaTen FROM NguoiDung"), eq("ND00000003")))
          .thenReturn(new LinkedHashMap<>(Map.of("HoVaTen", "Phạm Thu Ngân")));

      StaffController controller =
          new StaffController(
              db,
              mock(OrderService.class),
              mock(InventoryService.class),
              mock(PasswordEncoder.class),
              mock(Idempotency.class),
              mock(NotificationService.class),
              mock(MediaService.class));

      Authentication shipperAuth = auth("ND00000005", "ROLE_STAFF_SHIPPER");
      Authentication cashierAuth = auth("ND00000003", "ROLE_STAFF_CASHIER");

      // 1. Kiểm tra tách bạch tiền mặt COD cần nộp (340k) vs VietQR tại cửa (500k)
      Map<String, Object> summary = controller.shipperSettlement(shipperAuth, null);
      assertEquals(0, BigDecimal.valueOf(340_000).compareTo(Db.money(summary, "unsettledAmount")));
      assertEquals(0, BigDecimal.valueOf(500_000).compareTo(Db.money(summary, "doorVietQrAmount")));

      // 2. Tạo phiếu quyết toán lần 1
      Map<String, Object> created =
          controller.settle(
              shipperAuth,
              new StaffController.SettleRequest("TIEN_MAT", null, "Nộp cuối ca", null));
      String settlementId = Db.text(created, "id");
      assertEquals("CHO_THU_NGAN_XAC_NHAN", created.get("status"));

      // 3. Chặn nộp trùng lần 2 khi phiếu đang chờ xác nhận (Double-settlement guard)
      Problem duplicate =
          assertThrows(
              Problem.class,
              () ->
                  controller.settle(
                      shipperAuth,
                      new StaffController.SettleRequest("TIEN_MAT", null, "Nộp trùng", null)));
      assertEquals(409, duplicate.status);
      assertEquals("NO_UNSETTLED_COD", duplicate.code);

      // 4. Thu ngân từ chối phiếu -> đơn DH00000001 được mở khóa để nộp lại
      Map<String, Object> rejected =
          controller.rejectCodSettlement(
              settlementId,
              new StaffController.SettlementDecision(null, null, "Đếm thiếu 20k"),
              cashierAuth);
      assertEquals("TU_CHOI", rejected.get("status"));

      // 5. Shipper lập lại phiếu Tiền mặt -> Thu ngân đang mở ca CA000001 bấm Xác nhận
      Map<String, Object> recreated =
          controller.settle(
              shipperAuth,
              new StaffController.SettleRequest("TIEN_MAT", null, "Đã bổ sung đủ", null));
      String secondId = Db.text(recreated, "id");

      when(db.rows(contains("FROM CaLamViecThuNgan WHERE MaThuNgan=? AND TrangThaiCa='DANG_MO'"), eq("ND00000003")))
          .thenReturn(List.of(new LinkedHashMap<>(Map.of("MaCaLamViec", "CA000001"))));

      Map<String, Object> confirmed =
          controller.confirmCodSettlement(
              secondId,
              new StaffController.SettlementDecision("TIEN_MAT", null, "Đã bỏ két"),
              cashierAuth);
      assertEquals("DA_QUYET_TOAN", confirmed.get("status"));
      assertEquals("CA000001", confirmed.get("shiftId"));

      // Thêm 1 phiếu COD Chuyển khoản đã xác nhận (600,000đ) -> KHÔNG ĐƯỢC cộng vào két tiền mặt!
      runtime.put(
          "codsettlements",
          "QT_BANK_01",
          RuntimeState.row(
              "id", "QT_BANK_01",
              "shipperId", "ND00000005",
              "amount", BigDecimal.valueOf(600_000),
              "method", "CHUYEN_KHOAN",
              "status", "DA_QUYET_TOAN",
              "shiftId", "CA000001"));

      // 6. Kiểm tra công thức két tiền mặt POS:
      // openingCash (1,000,000) + cashSales (200,000) + codCashIn (340,000) = 1,540,000
      // (vietQrSales = 350,000 và COD CHUYEN_KHOAN = 600,000 tuyệt đối không cộng vào expectedCash!)
      Map<String, Object> shiftRow = new LinkedHashMap<>();
      shiftRow.put("shiftId", "CA000001");
      shiftRow.put("cashierId", "ND00000003");
      shiftRow.put("openingCash", BigDecimal.valueOf(1_000_000));
      shiftRow.put("status", "DANG_MO");
      when(db.one(contains("FROM CaLamViecThuNgan WHERE MaCaLamViec=?"), eq("CA000001")))
          .thenReturn(shiftRow);
      when(db.one(contains("PhuongThucThanhToan = 'TIEN_MAT_TAI_QUAY'") , eq("CA000001"), eq("CA000001"), eq("CA000001")))
          .thenAnswer(
              inv -> {
                String sql = inv.getArgument(0);
                if (sql.contains("AS gross")) return Map.of("gross", BigDecimal.valueOf(200_000));
                return Map.of("amount", BigDecimal.ZERO);
              });
      when(db.one(contains("PhuongThucThanhToan = 'VIETQR_TAI_QUAY'"), eq("CA000001"), eq("CA000001"), eq("CA000001")))
          .thenAnswer(
              inv -> {
                String sql = inv.getArgument(0);
                if (sql.contains("AS gross")) return Map.of("gross", BigDecimal.valueOf(350_000));
                return Map.of("amount", BigDecimal.ZERO);
              });

      Map<String, Object> shiftInfo = controller.shift("CA000001", cashierAuth);
      assertEquals(0, BigDecimal.valueOf(200_000).compareTo(Db.money(shiftInfo, "cashSales")));
      assertEquals(0, BigDecimal.valueOf(350_000).compareTo(Db.money(shiftInfo, "vietQrSales")));
      assertEquals(0, BigDecimal.valueOf(340_000).compareTo(Db.money(shiftInfo, "codCashIn")));
      assertEquals(1, ((Number) shiftInfo.get("codSettlementCount")).intValue());
      assertEquals(0, BigDecimal.valueOf(1_540_000).compareTo(Db.money(shiftInfo, "expectedCash")));
    }
  }

  @Test
  void warehouseBlockedFromReturningCompletedOrderAndUnassignRecallsInTransit() {
    Db db = mock(Db.class);
    OrderService orders = new OrderService(db, mock(InventoryService.class), mock(Idempotency.class));

    // 1. Thủ kho cố tình gọi receive-return trên đơn đã HOAN_TAT -> bị chặn 403
    when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000026")))
        .thenReturn(
            new LinkedHashMap<>(
                Map.of("MaDonHang", "DH00000026", "TrangThaiDonHang", "HOAN_TAT")));
    when(db.count(contains("IN ('ROLE_SHOP_ADMIN','ROLE_STAFF_CASHIER')"), eq("ND00000004")))
        .thenReturn(0L);

    Problem blocked =
        assertThrows(
            Problem.class,
            () -> orders.cancel("DH00000026", "ND00000004", false, true, true));
    assertEquals(403, blocked.status);
    assertEquals("RETURN_REQUIRES_APPROVAL", blocked.code);

    // 2. Thu hồi kiện bàn giao nhầm Shipper khi đang DANG_GIAO_HANG -> về DANG_DONG_GOI
    when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000028")))
        .thenReturn(
            new LinkedHashMap<>(
                Map.of(
                    "MaDonHang", "DH00000028",
                    "TrangThaiDonHang", "DANG_GIAO_HANG",
                    "MaNguoiGiaoHang", "ND00000005")));
    when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000028")))
        .thenReturn(
            new LinkedHashMap<>(
                Map.of(
                    "orderId", "DH00000028",
                    "status", "DANG_DONG_GOI",
                    "discount", BigDecimal.ZERO,
                    "shippingFee", BigDecimal.ZERO)));
    when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000028")))
        .thenReturn(List.of());

    Map<String, Object> unassigned = orders.transition("DH00000028", "ND00000004", "unassign", null);
    assertEquals("DANG_DONG_GOI", unassigned.get("status"));
    verify(db)
        .exec(
            contains("SET TrangThaiDonHang='DANG_DONG_GOI',MaNguoiGiaoHang=NULL"),
            eq("DH00000028"));

    // 3. Chặn thu hồi nếu đơn đã HOAN_TAT -> 409
    Problem cannotUnassignCompleted =
        assertThrows(
            Problem.class,
            () -> orders.transition("DH00000026", "ND00000004", "unassign", null));
    assertEquals(409, cannotUnassignCompleted.status);
  }

  @Test
  void damagedInventoryLifecycleDoubleResolveGuardReopenAndRefund() throws Exception {
    var mapper = JsonMapper.builder().build();
    try (var runtime = new RuntimeState(tempDir.resolve("rt4").toString(), mapper)) {
      Db db = mock(Db.class);
      when(db.runtime()).thenReturn(runtime);
      InventoryService stock = mock(InventoryService.class);
      OrderService orders = new OrderService(db, stock, mock(Idempotency.class));

      // 1. Kho nhận hoàn kiện TRA_HANG phân loại hàng lỗi (restock = false) -> sinh bản ghi damageditems
      when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000027")))
          .thenReturn(
              new LinkedHashMap<>(
                  Map.of("MaDonHang", "DH00000027", "TrangThaiDonHang", "TRA_HANG")));
      when(db.count(contains("FROM BienDongKho WHERE MaThamChieu=?"), eq("DH00000027")))
          .thenReturn(0L);
      when(db.rows(contains("FROM ChiTietDonHang c LEFT JOIN BienTheSanPham b"), eq("DH00000027")))
          .thenReturn(
              List.of(
                  new LinkedHashMap<>(
                      Map.of(
                          "MaBienThe", "BT00000007",
                          "SoLuong", 2,
                          "TenSanPhamLucDatHang", "Áo Kiểu Khăn Buộc",
                          "TenMauLucDatHang", "Xám",
                          "KichCoLucDatHang", "M",
                          "MaQuanLyHangHoa", "YFS-W-AKB-007-XAM-M"))));
      when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000027")))
          .thenReturn(
              new LinkedHashMap<>(
                  Map.of(
                      "orderId", "DH00000027",
                      "status", "TRA_HANG",
                      "discount", BigDecimal.ZERO,
                      "shippingFee", BigDecimal.ZERO)));
      when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000027")))
          .thenReturn(List.of());

      orders.cancel("DH00000027", "ND00000004", false, true, false);

      String dmgId = "HL-DH00000027-BT00000007";
      Map<String, Object> dmg = runtime.findById("damageditems", dmgId);
      assertNotNull(dmg);
      assertEquals("CHO_XU_LY_LOI", dmg.get("disposition"));
      assertEquals(2, ((Number) dmg.get("quantity")).intValue());

      // 2. Admin chốt xử lý hàng lỗi: PHUC_HOI_TON_KHO -> cộng +2 tồn kho, bấm lần 2 bị chặn 409
      when(db.rows(contains("WHERE b.GhiChu='Hàng hoàn lỗi - chuyển kho chờ thanh lý'")))
          .thenReturn(List.of());
      StaffController controller =
          new StaffController(
              db,
              orders,
              stock,
              mock(PasswordEncoder.class),
              mock(Idempotency.class),
              mock(NotificationService.class),
              mock(MediaService.class));

      Authentication adminAuth = auth("ND00000000", "ROLE_SHOP_ADMIN");
      Map<String, Object> resolved =
          controller.resolveDamagedItem(
              dmgId,
              new StaffController.DamagedResolution("PHUC_HOI_TON_KHO", BigDecimal.ZERO, "Đã giặt sạch và đóng tem mới"),
              adminAuth);
      assertEquals("PHUC_HOI_TON_KHO", resolved.get("disposition"));
      verify(stock)
          .move(
              eq("BT00000007"),
              eq(2),
              eq("NHAP_KHO_BO_SUNG"),
              eq("DH00000027"),
              eq("ND00000000"),
              contains("Phục hồi hàng hoàn"));

      Problem secondResolve =
          assertThrows(
              Problem.class,
              () ->
                  controller.resolveDamagedItem(
                      dmgId,
                      new StaffController.DamagedResolution("PHUC_HOI_TON_KHO", BigDecimal.ZERO, "Bấm nhầm lần 2"),
                      adminAuth));
      assertEquals(409, secondResolve.status);
      assertEquals("ALREADY_RESOLVED", secondResolve.code);

      // 3. Mở lại đơn bấm nhầm Hoàn tất bị chặn nếu đơn đã nằm trong phiếu quyết toán COD
      runtime.put(
          "codsettlements",
          "QT_LOCK_1",
          RuntimeState.row(
              "id", "QT_LOCK_1",
              "status", "CHO_THU_NGAN_XAC_NHAN",
              "orderIds", List.of("DH00000030")));
      when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000030")))
          .thenReturn(
              new LinkedHashMap<>(
                  Map.of(
                      "MaDonHang", "DH00000030",
                      "KenhBanHang", "ONLINE_APP",
                      "TrangThaiDonHang", "HOAN_TAT",
                      "PhuongThucThanhToan", "COD_TIEN_MAT_KHI_NHAN")));
      when(db.count(contains("FROM DanhGiaSanPham"), eq("DH00000030"))).thenReturn(0L);

      Problem settledLock =
          assertThrows(
              Problem.class,
              () -> orders.reopenDeliveredOrder("DH00000030", "ND00000000", "Shipper bấm nhầm"));
      assertEquals(409, settledLock.status);
      assertEquals("ORDER_ALREADY_SETTLED", settledLock.code);

      // 4. Hoàn tiền đơn đã hủy có TrangThaiThanhToan = DA_THANH_TOAN -> DA_HOAN_TIEN
      when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000031")))
          .thenReturn(
              new LinkedHashMap<>(
                  Map.of(
                      "MaDonHang", "DH00000031",
                      "TrangThaiDonHang", "DA_HUY",
                      "TrangThaiThanhToan", "DA_THANH_TOAN")));
      when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000031")))
          .thenReturn(
              new LinkedHashMap<>(
                  Map.of(
                      "orderId", "DH00000031",
                      "status", "DA_HUY",
                      "paymentStatus", "DA_HOAN_TIEN",
                      "discount", BigDecimal.ZERO,
                      "shippingFee", BigDecimal.ZERO)));
      when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000031")))
          .thenReturn(List.of());

      Map<String, Object> refunded =
          orders.markRefunded("DH00000031", "ND00000000", "RF998877", "Hoàn tiền VietQR");
      assertEquals("DA_HOAN_TIEN", refunded.get("paymentStatus"));
      verify(db)
          .exec(
              contains("SET TrangThaiThanhToan='DA_HOAN_TIEN'"),
              contains("RF998877"),
              eq("DH00000031"));
    }
  }

  @Test
  void vietnameseLabelsCoversAllNewOperationalCodes() {
    List<String> codes =
        List.of(
            "TIEN_MAT",
            "CHUYEN_KHOAN",
            "VIETQR_SHOP_TAI_CUA",
            "CHO_THU_NGAN_XAC_NHAN",
            "DA_QUYET_TOAN",
            "TU_CHOI",
            "CHO_XU_LY_LOI",
            "PHUC_HOI_TON_KHO",
            "DA_THANH_LY",
            "DA_XUAT_HUY",
            "DA_HOAN_TIEN",
            "TRA_HANG");
    for (String code : codes) {
      String label = VietnameseLabels.label(code);
      assertNotEquals(code, label, "Missing Vietnamese label for code: " + code);
      assertFalse(label.isBlank());
    }
  }
}
