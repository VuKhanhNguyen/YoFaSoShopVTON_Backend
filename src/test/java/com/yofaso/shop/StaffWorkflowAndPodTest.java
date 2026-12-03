package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.ai.AiClient;
import com.yofaso.shop.ai.MediaService;
import com.yofaso.shop.ai.R2Storage;
import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Idempotency;
import com.yofaso.shop.common.InMemoryEphemeralStore;
import com.yofaso.shop.common.Problem;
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
import java.util.*;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.mockito.ArgumentCaptor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.password.PasswordEncoder;

/**
 * Bộ kiểm thử tự động toàn diện cho chuỗi nghiệp vụ Nhân viên (Shipper, Kho, Thu ngân POS, Admin),
 * bảng SQL QuyetToanCOD, KhoHangLoi, CaLamViecThuNgan (rejectShift & financeReport) và ảnh POD R2 Private.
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
    Db db = mock(Db.class);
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

    assertEquals(200, controller.podPhoto("DH00000026", auth("ND00000001", "ROLE_CUSTOMER")).getStatusCode().value());
    assertArrayEquals(png, controller.podPhoto("DH00000026", auth("ND00000001", "ROLE_CUSTOMER")).getBody());
    assertEquals(404, assertThrows(Problem.class, () -> controller.podPhoto("DH00000026", auth("ND00000099", "ROLE_CUSTOMER"))).status);
    assertEquals(200, controller.podPhoto("DH00000026", auth("ND00000005", "ROLE_STAFF_SHIPPER")).getStatusCode().value());
    assertEquals(404, assertThrows(Problem.class, () -> controller.podPhoto("DH00000026", auth("ND00000006", "ROLE_STAFF_SHIPPER"))).status);
    assertEquals(404, assertThrows(Problem.class, () -> controller.podPhoto("DH00000026", auth("ND00000004", "ROLE_STAFF_WAREHOUSE"))).status);
    assertEquals(404, assertThrows(Problem.class, () -> controller.podPhoto("DH00000026", auth("ND00000003", "ROLE_STAFF_CASHIER"))).status);
    assertEquals(200, controller.podPhoto("DH00000026", auth("ND00000000", "ROLE_SHOP_ADMIN")).getStatusCode().value());
  }

  @Test
  void deliverOrderKeepsCodCollectAmountAndSetsDoorVietQrEnumOnDonHang() {
    Db db = mock(Db.class);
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
    summaryRow.put("paymentMethod", "COD_VIETQR_KHI_NHAN");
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
    verify(db)
        .exec(
            contains("PhuongThucThanhToan='COD_VIETQR_KHI_NHAN'"),
            eq("FT26333999"),
            eq("DH00000026"));

    assertEquals(true, delivered.get("hasPodPhoto"));
    assertEquals("/api/v1/orders/DH00000026/pod-photo", delivered.get("podPhotoUrl"));
    assertEquals(true, delivered.get("collectedViaVietQr"));
    assertEquals("VIETQR_SHOP_TAI_CUA", delivered.get("collectedMethod"));
  }

  @Test
  void posOrderCheckoutSavesVietQrTaiQuayAndShiftId() {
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
    variantRow.put("SoLuongTonKho", 10);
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
            eq("CA000001"),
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
  void codSettlementSqlDoubleSubmitGuardRejectUnlockAndPosShiftExpectedCashFormula() {
    // Giả lập trạng thái SQL in-memory cho DonHang.MaQuyetToan và bảng QuyetToanCOD
    Map<String, Map<String, Object>> ordersTable = new LinkedHashMap<>();
    ordersTable.put(
        "DH00000001",
        Db.row(
            "orderId", "DH00000001",
            "recipientName", "Nguyễn Văn A",
            "phone", "0905111222",
            "address", "Đà Nẵng",
            "collectAmount", BigDecimal.valueOf(340_000),
            "paymentMethod", "COD_TIEN_MAT_KHI_NHAN",
            "settlementId", null));
    ordersTable.put(
        "DH00000002",
        Db.row(
            "orderId", "DH00000002",
            "recipientName", "Trần Thị B",
            "phone", "0905333444",
            "address", "Đà Nẵng",
            "collectAmount", BigDecimal.valueOf(500_000),
            "paymentMethod", "COD_VIETQR_KHI_NHAN",
            "settlementId", null));
    Map<String, Map<String, Object>> settlements = new LinkedHashMap<>();
    int[] qtSeq = {0};

    Db db = new Db(null, new InMemoryEphemeralStore()) {
      @Override
      public String nextId(String prefix) {
        if ("QT".equals(prefix)) return String.format("QT%08d", ++qtSeq[0]);
        return prefix + "00000001";
      }

      @Override
      public List<Map<String, Object>> rows(String sql, Object... args) {
        if (sql.contains("PhuongThucThanhToan='COD_TIEN_MAT_KHI_NHAN'") && sql.contains("MaQuyetToan IS NULL")) {
          return ordersTable.values().stream()
              .filter(o -> "COD_TIEN_MAT_KHI_NHAN".equals(o.get("paymentMethod")) && o.get("settlementId") == null)
              .map(o -> (Map<String, Object>) new LinkedHashMap<>(o))
              .toList();
        }
        if (sql.contains("PhuongThucThanhToan='COD_VIETQR_KHI_NHAN'")) {
          return ordersTable.values().stream()
              .filter(o -> "COD_VIETQR_KHI_NHAN".equals(o.get("paymentMethod")))
              .map(o -> (Map<String, Object>) new LinkedHashMap<>(o))
              .toList();
        }
        if (sql.contains("FROM QuyetToanCOD q WHERE q.MaNhanVienGiaoVan=?")) {
          String sid = String.valueOf(args[0]);
          return settlements.values().stream()
              .filter(s -> sid.equals(s.get("shipperId")))
              .map(s -> (Map<String, Object>) new LinkedHashMap<>(s))
              .toList();
        }
        if (sql.contains("FROM CaLamViecThuNgan WHERE MaThuNgan=? AND TrangThaiCa='DANG_MO'")) {
          return List.of(Db.row("MaCaLamViec", "CA000001"));
        }
        if (sql.contains("FROM QuyetToanCOD") && sql.contains("PhuongThucNop='TIEN_MAT'")) {
          String shiftId = String.valueOf(args[0]);
          BigDecimal sum = BigDecimal.ZERO;
          int cnt = 0;
          for (var s : settlements.values()) {
            if (shiftId.equals(s.get("shiftId"))
                && "DA_QUYET_TOAN".equals(s.get("status"))
                && "TIEN_MAT".equals(s.get("method"))) {
              sum = sum.add(Db.money(s, "amount"));
              cnt++;
            }
          }
          return List.of(Db.row("total", sum, "cnt", cnt));
        }
        return List.of();
      }

      @Override
      public Map<String, Object> one(String sql, Object... args) {
        if (sql.contains("SELECT HoVaTen, SoDienThoai FROM NguoiDung")) {
          return Db.row("HoVaTen", "Lê Giao Vận", "SoDienThoai", "0911222333");
        }
        if (sql.contains("FROM QuyetToanCOD q") && sql.contains("WHERE q.MaQuyetToan=?")) {
          var s = settlements.get(String.valueOf(args[0]));
          if (s == null) throw new Problem(404, "NOT_FOUND", "Không tìm thấy phiếu.");
          return new LinkedHashMap<>(s);
        }
        if (sql.contains("FROM CaLamViecThuNgan WHERE MaCaLamViec=?")) {
          return Db.row("shiftId", "CA000001", "cashierId", "ND00000003", "openingCash", BigDecimal.valueOf(1_000_000), "status", "DANG_MO");
        }
        if (sql.contains("PhuongThucThanhToan = 'TIEN_MAT_TAI_QUAY'")) {
          return sql.contains("AS gross") ? Map.of("gross", BigDecimal.valueOf(200_000)) : Map.of("amount", BigDecimal.ZERO);
        }
        if (sql.contains("PhuongThucThanhToan = 'VIETQR_TAI_QUAY'")) {
          return sql.contains("AS gross") ? Map.of("gross", BigDecimal.valueOf(350_000)) : Map.of("amount", BigDecimal.ZERO);
        }
        return new LinkedHashMap<>();
      }

      @Override
      public int exec(String sql, Object... args) {
        if (sql.startsWith("INSERT INTO QuyetToanCOD")) {
          String id = String.valueOf(args[0]);
          settlements.put(
              id,
              Db.row(
                  "id", id,
                  "shipperId", args[1],
                  "shipperName", "Lê Giao Vận",
                  "shipperPhone", "0911222333",
                  "shiftId", null,
                  "amount", args[2],
                  "orderIdsJson", args[3],
                  "method", args[4],
                  "transferRef", args[5] == null ? "" : args[5],
                  "note", args[6] == null ? "" : args[6],
                  "status", "CHO_THU_NGAN_XAC_NHAN",
                  "createdAt", java.time.Instant.now().toString()));
          return 1;
        }
        if (sql.startsWith("UPDATE DonHang SET MaQuyetToan=? WHERE MaDonHang IN")) {
          String qtId = String.valueOf(args[0]);
          int updated = 0;
          for (int i = 1; i < args.length; i++) {
            var o = ordersTable.get(String.valueOf(args[i]));
            if (o != null && o.get("settlementId") == null) {
              o.put("settlementId", qtId);
              updated++;
            }
          }
          return updated;
        }
        if (sql.startsWith("UPDATE QuyetToanCOD SET TrangThai='TU_CHOI'")) {
          var s = settlements.get(String.valueOf(args[2]));
          s.put("status", "TU_CHOI");
          s.put("handlerId", args[0]);
          s.put("rejectReason", args[1]);
          s.put("handledAt", java.time.Instant.now().toString());
          return 1;
        }
        if (sql.startsWith("UPDATE DonHang SET MaQuyetToan=NULL WHERE MaQuyetToan=?")) {
          String qtId = String.valueOf(args[0]);
          ordersTable.values().stream()
              .filter(o -> qtId.equals(o.get("settlementId")))
              .forEach(o -> o.put("settlementId", null));
          return 1;
        }
        if (sql.startsWith("UPDATE QuyetToanCOD SET TrangThai='DA_QUYET_TOAN'")) {
          var s = settlements.get(String.valueOf(args[5]));
          s.put("status", "DA_QUYET_TOAN");
          s.put("method", args[0]);
          s.put("transferRef", args[1] == null ? "" : args[1]);
          s.put("note", args[2] == null ? "" : args[2]);
          s.put("shiftId", args[3]);
          s.put("handlerId", args[4]);
          s.put("handlerName", "Phạm Thu Ngân");
          s.put("handledAt", java.time.Instant.now().toString());
          return 1;
        }
        return 1;
      }
    };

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

    // 1. Tách bạch tiền mặt COD cần nộp (340k) vs VietQR tại cửa (500k)
    Map<String, Object> summary = controller.shipperSettlement(shipperAuth, null);
    assertEquals(0, BigDecimal.valueOf(340_000).compareTo(Db.money(summary, "unsettledAmount")));
    assertEquals(0, BigDecimal.valueOf(500_000).compareTo(Db.money(summary, "doorVietQrAmount")));

    // 2. Tạo phiếu quyết toán lần 1 -> sinh mã chuẩn QT00000001
    Map<String, Object> created =
        controller.settle(shipperAuth, new StaffController.SettleRequest("TIEN_MAT", null, "Nộp cuối ca", null));
    String settlementId = Db.text(created, "id");
    assertEquals("QT00000001", settlementId);
    assertEquals("CHO_THU_NGAN_XAC_NHAN", created.get("status"));
    assertEquals("QT00000001", ordersTable.get("DH00000001").get("settlementId"));

    // 3. Chặn nộp trùng lần 2 -> 409 NO_UNSETTLED_COD
    Problem duplicate =
        assertThrows(
            Problem.class,
            () -> controller.settle(shipperAuth, new StaffController.SettleRequest("TIEN_MAT", null, "Nộp trùng", null)));
    assertEquals(409, duplicate.status);
    assertEquals("NO_UNSETTLED_COD", duplicate.code);

    // 4. Thu ngân từ chối -> mở khóa DonHang.MaQuyetToan=NULL, giữ nguyên orderIds lịch sử trên phiếu TU_CHOI
    Map<String, Object> rejected =
        controller.rejectCodSettlement(settlementId, new StaffController.SettlementDecision(null, null, "Đếm thiếu 20k"), cashierAuth);
    assertEquals("TU_CHOI", rejected.get("status"));
    assertEquals(List.of("DH00000001"), rejected.get("orderIds"));
    assertNull(ordersTable.get("DH00000001").get("settlementId"));

    // 5. Shipper lập lại phiếu -> Thu ngân xác nhận gắn vào ca CA000001
    Map<String, Object> recreated =
        controller.settle(shipperAuth, new StaffController.SettleRequest("TIEN_MAT", null, "Đã bổ sung đủ", null));
    String secondId = Db.text(recreated, "id");
    assertEquals("QT00000002", secondId);

    Map<String, Object> confirmed =
        controller.confirmCodSettlement(secondId, new StaffController.SettlementDecision("TIEN_MAT", null, "Đã bỏ két"), cashierAuth);
    assertEquals("DA_QUYET_TOAN", confirmed.get("status"));
    assertEquals("CA000001", confirmed.get("shiftId"));

    // Thêm phiếu COD chuyển khoản 600k -> KHÔNG được cộng vào két tiền mặt
    settlements.put(
        "QT00000003",
        Db.row("id", "QT00000003", "shipperId", "ND00000005", "amount", BigDecimal.valueOf(600_000),
            "method", "CHUYEN_KHOAN", "status", "DA_QUYET_TOAN", "shiftId", "CA000001"));

    // 6. Kiểm tra công thức két tiền mặt POS: 1,000,000 + 200,000 + 340,000 = 1,540,000
    Map<String, Object> shiftInfo = controller.shift("CA000001", cashierAuth);
    assertEquals(0, BigDecimal.valueOf(200_000).compareTo(Db.money(shiftInfo, "cashSales")));
    assertEquals(0, BigDecimal.valueOf(350_000).compareTo(Db.money(shiftInfo, "vietQrSales")));
    assertEquals(0, BigDecimal.valueOf(340_000).compareTo(Db.money(shiftInfo, "codCashIn")));
    assertEquals(1, ((Number) shiftInfo.get("codSettlementCount")).intValue());
    assertEquals(0, BigDecimal.valueOf(1_540_000).compareTo(Db.money(shiftInfo, "expectedCash")));
  }

  @Test
  void rejectShiftClearsClosedAtCloseGuardsPendingCodAndFinanceReportExcludesOpeningAndCod() {
    Db db = mock(Db.class);
    StaffController controller =
        new StaffController(
            db,
            mock(OrderService.class),
            mock(InventoryService.class),
            mock(PasswordEncoder.class),
            mock(Idempotency.class),
            mock(NotificationService.class),
            mock(MediaService.class));

    // 1. rejectShift phải đặt lại ThoiGianDongCa=NULL
    when(db.exec(contains("SET TrangThaiCa='DANG_MO', ThoiGianDongCa=NULL"), eq("CA000001"))).thenReturn(1);
    var rej = controller.rejectShift("CA000001", auth("ND00000001", "ROLE_SHOP_ADMIN"));
    assertEquals(true, rej.get("rejected"));
    verify(db).exec(contains("ThoiGianDongCa=NULL"), eq("CA000001"));

    // 2. Đóng ca bị chặn 409 PENDING_COD_SETTLEMENT khi còn phiếu COD tiền mặt chưa xác nhận
    when(db.one(contains("FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE"), eq("ND00000003")))
        .thenReturn(Map.of("MaNguoiDung", "ND00000003"));
    when(db.count(contains("FROM QuyetToanCOD WHERE TrangThai='CHO_THU_NGAN_XAC_NHAN' AND PhuongThucNop='TIEN_MAT'")))
        .thenReturn(2L);
    Problem blockedClose =
        assertThrows(
            Problem.class,
            () -> controller.close("CA000001", new StaffController.ShiftMoney(BigDecimal.valueOf(2_000_000), "Kết ca"), auth("ND00000003", "ROLE_STAFF_CASHIER")));
    assertEquals(409, blockedClose.status);
    assertEquals("PENDING_COD_SETTLEMENT", blockedClose.code);

    // 3. financeReport trừ TienMatDauCa & codCashIn khỏi cash.actual và phân loại VT006 là VANG_LAI
    when(db.rows(anyString())).thenReturn(List.of());
    when(db.count(anyString())).thenReturn(10L);
    when(db.one(contains("PhuongThucThanhToan IN ('VIETQR_CHUYEN_KHOAN_ONLINE', 'VIETQR_TAI_QUAY', 'COD_VIETQR_KHI_NHAN')")))
        .thenReturn(Map.of("total", BigDecimal.valueOf(900_000)));
    when(db.one(contains("AND d.PhuongThucThanhToan='TIEN_MAT_TAI_QUAY'")))
        .thenReturn(Map.of("total", BigDecimal.valueOf(500_000)));
    when(db.one(contains("SUM(c.TienMatKiemDemThucTe - c.TienMatDauCa)")))
        .thenReturn(Map.of("total", BigDecimal.valueOf(500_000)));
    when(db.one(contains("AND d.PhuongThucThanhToan='COD_TIEN_MAT_KHI_NHAN'")))
        .thenReturn(Map.of("total", BigDecimal.valueOf(780_000)));
    when(db.one(contains("SELECT COALESCE(SUM(CASE WHEN TrangThai='DA_QUYET_TOAN'")))
        .thenReturn(Map.of("confirmed", BigDecimal.valueOf(780_000), "pending", BigDecimal.ZERO));

    Map<String, Object> report = controller.financeReport();
    @SuppressWarnings("unchecked")
    List<Map<String, Object>> flows = (List<Map<String, Object>>) report.get("flows");
    var cashFlow = flows.stream().filter(f -> "cash".equals(f.get("id"))).findFirst().orElseThrow();
    var codFlow = flows.stream().filter(f -> "cod".equals(f.get("id"))).findFirst().orElseThrow();
    assertEquals(0, BigDecimal.valueOf(500_000).compareTo(Db.money(cashFlow, "actual")));
    assertEquals(0, BigDecimal.valueOf(780_000).compareTo(Db.money(codFlow, "actual")));
    verify(db).rows(contains("ROLE_WALK_IN_CUSTOMER"));
    verify(db).one(contains("SUM(c.TienMatKiemDemThucTe - c.TienMatDauCa)"));
  }

  @Test
  void warehouseBlockedFromReturningCompletedOrderAndUnassignRecallsInTransit() {
    Db db = mock(Db.class);
    OrderService orders = new OrderService(db, mock(InventoryService.class), mock(Idempotency.class));

    when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000026")))
        .thenReturn(new LinkedHashMap<>(Map.of("MaDonHang", "DH00000026", "TrangThaiDonHang", "HOAN_TAT")));
    when(db.count(contains("IN ('ROLE_SHOP_ADMIN','ROLE_STAFF_CASHIER')"), eq("ND00000004"))).thenReturn(0L);

    Problem blocked = assertThrows(Problem.class, () -> orders.cancel("DH00000026", "ND00000004", false, true, true));
    assertEquals(403, blocked.status);
    assertEquals("RETURN_REQUIRES_APPROVAL", blocked.code);

    when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000028")))
        .thenReturn(new LinkedHashMap<>(Map.of("MaDonHang", "DH00000028", "TrangThaiDonHang", "DANG_GIAO_HANG", "MaNguoiGiaoHang", "ND00000005")));
    when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000028")))
        .thenReturn(new LinkedHashMap<>(Map.of("orderId", "DH00000028", "status", "DANG_DONG_GOI", "discount", BigDecimal.ZERO, "shippingFee", BigDecimal.ZERO)));
    when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000028"))).thenReturn(List.of());

    Map<String, Object> unassigned = orders.transition("DH00000028", "ND00000004", "unassign", null);
    assertEquals("DANG_DONG_GOI", unassigned.get("status"));
    verify(db).exec(contains("SET TrangThaiDonHang='DANG_DONG_GOI',MaNguoiGiaoHang=NULL"), eq("DH00000028"));

    assertEquals(409, assertThrows(Problem.class, () -> orders.transition("DH00000026", "ND00000004", "unassign", null)).status);
  }

  @Test
  void damagedInventorySqlLifecycleDoubleResolveGuardReopenAndRefund() {
    Map<String, Map<String, Object>> damagedTable = new LinkedHashMap<>();
    InventoryService stock = mock(InventoryService.class);
    Db db = new Db(null, new InMemoryEphemeralStore()) {
      @Override
      public String nextId(String prefix) {
        return prefix + "00000001";
      }

      @Override
      public Map<String, Object> one(String sql, Object... args) {
        if (sql.contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE")) {
          String id = String.valueOf(args[0]);
          if ("DH00000027".equals(id)) return Db.row("MaDonHang", id, "TrangThaiDonHang", "TRA_HANG");
          if ("DH00000030".equals(id)) {
            return Db.row(
                "MaDonHang", id,
                "KenhBanHang", "ONLINE_APP",
                "TrangThaiDonHang", "HOAN_TAT",
                "PhuongThucThanhToan", "COD_TIEN_MAT_KHI_NHAN",
                "MaQuyetToan", "QT00000001");
          }
          if ("DH00000031".equals(id)) {
            return Db.row("MaDonHang", id, "TrangThaiDonHang", "DA_HUY", "TrangThaiThanhToan", "DA_THANH_TOAN");
          }
        }
        if (sql.startsWith(OrderService.SUMMARY)) {
          String id = String.valueOf(args[0]);
          return Db.row("orderId", id, "status", "DH00000031".equals(id) ? "DA_HUY" : "TRA_HANG",
              "paymentStatus", "DH00000031".equals(id) ? "DA_HOAN_TIEN" : "CHUA_THANH_TOAN",
              "discount", BigDecimal.ZERO, "shippingFee", BigDecimal.ZERO);
        }
        if (sql.contains("FROM KhoHangLoi k") && sql.contains("WHERE k.MaHangLoi=?")) {
          var item = damagedTable.get(String.valueOf(args[0]));
          if (item == null) throw new Problem(404, "NOT_FOUND", "Không có hàng lỗi.");
          return new LinkedHashMap<>(item);
        }
        return new LinkedHashMap<>();
      }

      @Override
      public long count(String sql, Object... args) {
        return 0L;
      }

      @Override
      public List<Map<String, Object>> rows(String sql, Object... args) {
        if (sql.contains("SELECT c.MaBienThe,c.SoLuong FROM ChiTietDonHang c WHERE c.MaDonHang=?")) {
          return List.of(Db.row("MaBienThe", "BT00000007", "SoLuong", 2));
        }
        return List.of();
      }

      @Override
      public int exec(String sql, Object... args) {
        if (sql.startsWith("INSERT IGNORE INTO KhoHangLoi")) {
          String id = String.valueOf(args[0]);
          damagedTable.put(
              id,
              Db.row(
                  "id", id,
                  "orderId", args[1],
                  "variantId", args[2],
                  "sku", "YFS-W-AKB-007-XAM-M",
                  "quantity", args[3],
                  "disposition", "CHO_XU_LY_LOI",
                  "recordedBy", args[4]));
        } else if (sql.startsWith("UPDATE KhoHangLoi SET TrangThaiXuLy=?")) {
          var item = damagedTable.get(String.valueOf(args[4]));
          item.put("disposition", args[0]);
          item.put("recoveredAmount", args[1]);
          item.put("note", args[2]);
          item.put("resolvedBy", args[3]);
        }
        return 1;
      }
    };

    OrderService orders = new OrderService(db, stock, mock(Idempotency.class));

    // 1. Kho nhận hoàn phân loại hàng lỗi (restock=false) -> ghi vào KhoHangLoi với mã HL00000001
    orders.cancel("DH00000027", "ND00000004", false, true, false);
    assertTrue(damagedTable.containsKey("HL00000001"));
    assertEquals("CHO_XU_LY_LOI", damagedTable.get("HL00000001").get("disposition"));

    // 2. Admin chốt PHUC_HOI_TON_KHO -> cộng +2 tồn kho, bấm lần 2 bị chặn 409 ALREADY_RESOLVED
    StaffController controller =
        new StaffController(
            db, orders, stock, mock(PasswordEncoder.class), mock(Idempotency.class),
            mock(NotificationService.class), mock(MediaService.class));
    Authentication adminAuth = auth("ND00000000", "ROLE_SHOP_ADMIN");
    Map<String, Object> resolved =
        controller.resolveDamagedItem(
            "HL00000001",
            new StaffController.DamagedResolution("PHUC_HOI_TON_KHO", BigDecimal.ZERO, "Đã giặt sạch"),
            adminAuth);
    assertEquals("PHUC_HOI_TON_KHO", resolved.get("disposition"));
    verify(stock).move(eq("BT00000007"), eq(2), eq("NHAP_KHO_BO_SUNG"), eq("DH00000027"), eq("ND00000000"), contains("Phục hồi hàng hoàn"));

    Problem secondResolve =
        assertThrows(
            Problem.class,
            () -> controller.resolveDamagedItem(
                "HL00000001",
                new StaffController.DamagedResolution("PHUC_HOI_TON_KHO", BigDecimal.ZERO, "Bấm lần 2"),
                adminAuth));
    assertEquals(409, secondResolve.status);
    assertEquals("ALREADY_RESOLVED", secondResolve.code);

    // 3. Mở lại đơn đã có MaQuyetToan bị chặn 409 ORDER_ALREADY_SETTLED
    Problem settledLock =
        assertThrows(
            Problem.class,
            () -> orders.reopenDeliveredOrder("DH00000030", "ND00000000", "Shipper bấm nhầm"));
    assertEquals(409, settledLock.status);
    assertEquals("ORDER_ALREADY_SETTLED", settledLock.code);

    // 4. Hoàn tiền đơn đã hủy đã thanh toán -> DA_HOAN_TIEN
    Map<String, Object> refunded = orders.markRefunded("DH00000031", "ND00000000", "RF998877", "Hoàn tiền VietQR");
    assertEquals("DA_HOAN_TIEN", refunded.get("paymentStatus"));
  }

  @Test
  void vietnameseLabelsCoversAllNewOperationalCodes() {
    List<String> codes =
        List.of(
            "TIEN_MAT",
            "CHUYEN_KHOAN",
            "VIETQR_SHOP_TAI_CUA",
            "COD_VIETQR_KHI_NHAN",
            "DIEM_THUONG",
            "ROLE_WALK_IN_CUSTOMER",
            "CONG_MUA_HANG",
            "DOI_GIAM_GIA",
            "HOAN_DOI_DIEM",
            "THU_HOI_CONG_DIEM",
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
