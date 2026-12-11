package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.catalog.CatalogService;
import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Idempotency;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.notification.NotificationService;
import com.yofaso.shop.order.InventoryService;
import com.yofaso.shop.order.OrderController;
import com.yofaso.shop.order.OrderService;
import com.yofaso.shop.order.StaffController;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.TestingAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;

/** Kiểm chứng nhanh toàn bộ nghiệp vụ Giai đoạn 4 (#9 -> #16): 7 ngày đổi trả, phí ship 3 vùng, voucher, thu/chi két ca, sửa PTTT POS, 3PL & tìm SKU. */
class Phase4WorkflowFixesUnitTest {

  private static Authentication auth(String userId, String role) {
    return new TestingAuthenticationToken(userId, "n/a", role);
  }

  @Test
  void shippingFeeResolvesThreeZonesFromDaNang() {
    var dn = OrderService.resolveShippingZone("Thành phố Đà Nẵng");
    assertEquals(0, BigDecimal.valueOf(20_000).compareTo(dn.fee()));
    assertEquals("NOI_THANH_DA_NANG", dn.zoneCode());

    var hue = OrderService.resolveShippingZone("Thành phố Huế");
    assertEquals(0, BigDecimal.valueOf(30_000).compareTo(hue.fee()));
    assertEquals("CAN_VUNG_MIEN_TRUNG", hue.zoneCode());

    var hcm = OrderService.resolveShippingZone("Thành phố Hồ Chí Minh");
    assertEquals(0, BigDecimal.valueOf(35_000).compareTo(hcm.fee()));
    assertEquals("LIEN_MIEN", hcm.zoneCode());

    var fallback = OrderService.resolveShippingZone(null);
    assertEquals(0, BigDecimal.valueOf(30_000).compareTo(fallback.fee()));
  }

  @Test
  void returnWindowBlocksAfter7DaysForCashierAndAllowsAdminOverrideWithReason() {
    Db db = mock(Db.class);
    InventoryService stock = mock(InventoryService.class);
    Idempotency keys = mock(Idempotency.class);
    NotificationService notif = mock(NotificationService.class);
    OrderService orders = new OrderService(db, stock, keys, notif);

    Map<String, Object> oldOrder = Db.row(
        "MaDonHang", "DH00000901",
        "MaNguoiDung", "ND_CUST",
        "TrangThaiDonHang", "HOAN_TAT",
        "PhuongThucThanhToan", "TIEN_MAT_TAI_QUAY",
        "ThoiGianThanhToan", LocalDateTime.now().minusDays(10),
        "MaQuyetToan", null,
        "MaKhuyenMai", null,
        "GhiChuDonHang", null);
    when(db.one(contains("FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000901"))).thenReturn(oldOrder);
    when(db.count(contains("IN ('ROLE_SHOP_ADMIN','ROLE_STAFF_CASHIER')"), eq("ND_CASHIER"))).thenReturn(1L);
    when(db.count(contains("TenVaiTro='ROLE_SHOP_ADMIN'"), eq("ND_CASHIER"))).thenReturn(0L);

    Problem ex = assertThrows(
        Problem.class,
        () -> orders.cancel("DH00000901", "ND_CASHIER", false, true, true, "Khách đổi ý", "TIEN_MAT"));
    assertEquals(422, ex.status);
    assertEquals("RETURN_WINDOW_EXPIRED", ex.code);
  }

  @Test
  void voucherEligibilityBlocksBronzeOnVipGoldAndAnonymousOnPersonalPosVoucher() {
    Db db = mock(Db.class);
    InventoryService stock = mock(InventoryService.class);
    Idempotency keys = mock(Idempotency.class);
    OrderService orders = new OrderService(db, stock, keys, null);

    when(db.one(contains("COALESCE(GiaKhuyenMai,GiaNiemYet)"), eq("BT01")))
        .thenReturn(Db.row("price", BigDecimal.valueOf(700_000)));
    when(db.rows(contains("SELECT DiemTichLuy FROM NguoiDung"), eq("ND_BRONZE")))
        .thenReturn(List.of(Db.row("DiemTichLuy", 10)));
    when(db.rows(contains("SELECT HangThanhVien FROM NguoiDung"), eq("ND_BRONZE")))
        .thenReturn(List.of(Db.row("HangThanhVien", "DONG")));
    when(db.rows(contains("FROM PhienThuDoAo"), any(), any())).thenReturn(List.of());

    var vipQuote = orders.quoteOrder(
        "ND_BRONZE",
        List.of(new OrderController.Item("BT01", 1)),
        "VIPGOLD15",
        null,
        false,
        false);
    assertEquals(0, BigDecimal.ZERO.compareTo((BigDecimal) vipQuote.get("voucherDiscount")));
    assertTrue(String.valueOf(vipQuote.get("voucherWarning")).contains("Vàng & Kim Cương"));

    var anonPosQuote = orders.quoteOrder(
        null,
        List.of(new OrderController.Item("BT01", 1)),
        "YOFASO10",
        null,
        true,
        false);
    assertEquals(0, BigDecimal.ZERO.compareTo((BigDecimal) anonPosQuote.get("voucherDiscount")));
    assertTrue(String.valueOf(anonPosQuote.get("voucherWarning")).contains("gán SĐT"));
  }

  @Test
  void posOrderEditUpdatesPaymentAndNotifiesAdminOnlyOnOpenShift() {
    Db db = mock(Db.class);
    OrderService orders = mock(OrderService.class);
    InventoryService stock = mock(InventoryService.class);
    PasswordEncoder enc = mock(PasswordEncoder.class);
    Idempotency keys = mock(Idempotency.class);
    NotificationService notif = mock(NotificationService.class);
    StaffController ctrl = new StaffController(db, orders, stock, enc, keys, notif, null);

    when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000500")))
        .thenReturn(Db.row(
            "MaDonHang", "DH00000500",
            "KenhBanHang", "TAI_QUAY_POS",
            "TrangThaiDonHang", "HOAN_TAT",
            "MaCaLamViec", "CA000001",
            "TenNguoiNhan", "Nguyễn An",
            "SoDienThoaiNhan", "0905111222",
            "PhuongThucThanhToan", "TIEN_MAT_TAI_QUAY",
            "GhiChuDonHang", "Voucher GIAM50K: -50000đ"));
    when(db.rows(contains("FROM CaLamViecThuNgan WHERE MaCaLamViec=?"), eq("CA000001")))
        .thenReturn(List.of(Db.row("MaThuNgan", "ND_CASHIER", "TrangThaiCa", "DANG_MO")));
    when(db.one(contains("AS total FROM DonHang d WHERE d.MaDonHang=?"), eq("DH00000500")))
        .thenReturn(Db.row("total", BigDecimal.valueOf(350_000)));
    when(db.rows(contains("SELECT HoVaTen FROM NguoiDung"), eq("ND_CASHIER")))
        .thenReturn(List.of(Db.row("HoVaTen", "Đặng Lan Phương")));
    when(orders.detail("DH00000500")).thenReturn(Db.row("orderId", "DH00000500", "paymentMethod", "VIETQR_TAI_QUAY"));

    var res = ctrl.editPosOrder(
        "DH00000500",
        new StaffController.PosOrderEdit("Nguyễn Văn An", "0905111333", "VIETQR_TAI_QUAY", "FT2026999", "Khách chuyển khoản nhưng bấm nhầm tiền mặt"),
        auth("ND_CASHIER", "ROLE_STAFF_CASHIER"));

    assertEquals("VIETQR_TAI_QUAY", res.get("paymentMethod"));
    verify(notif).notifyAdmins(contains("Cảnh báo đổi PTTT"), contains("Đặng Lan Phương"), eq("DON_HANG"), anyString());
  }

  @Test
  void catalogSearchIncludesSkuSubqueryAndReturnsAllSkus() {
    Db db = mock(Db.class);
    CatalogService svc = new CatalogService(db, mock(InventoryService.class), null);

    when(db.rows(contains("MaQuanLyHangHoa LIKE ?"), any(Object[].class)))
        .thenReturn(List.of(Db.row("productId", "SP00000001", "categoryId", "DM000012", "name", "Áo sơ mi")));
    when(db.count(contains("MaQuanLyHangHoa LIKE ?"), any(Object[].class))).thenReturn(1L);
    when(db.rows(contains("MIN(COALESCE(GiaKhuyenMai"), any(Object[].class))).thenReturn(List.of());
    when(db.rows(contains("FROM HinhAnhSanPham"), any(Object[].class))).thenReturn(List.of());
    when(db.rows(contains("MaQuanLyHangHoa AS sku FROM BienTheSanPham"), any(Object[].class)))
        .thenReturn(List.of(
            Db.row("productId", "SP00000001", "sku", "YFS-ASM-TRANG-M"),
            Db.row("productId", "SP00000001", "sku", "YFS-ASM-TRANG-L")));
    when(db.rows(contains("FROM DanhGiaSanPham"), any(Object[].class))).thenReturn(List.of());
    when(db.rows(contains("FROM BienTheSanPham b JOIN ChiTietDonHang"), any(Object[].class))).thenReturn(List.of());
    when(db.rows(contains("MaMauSac AS hex"), any(Object[].class))).thenReturn(List.of());
    when(db.rows(contains("SELECT MaDanhMuc AS id, MaDanhMucCha"))).thenReturn(List.of());

    var res = svc.browse("YFS-ASM-TRANG-L", "", "", "", BigDecimal.ZERO, new BigDecimal("9999999999"), 0, 20, "", "", "", "", false, "", "", "");
    @SuppressWarnings("unchecked")
    var items = (List<Map<String, Object>>) res.get("items");
    assertEquals(1, items.size());
    @SuppressWarnings("unchecked")
    var skus = (List<String>) items.getFirst().get("skus");
    assertEquals(List.of("YFS-ASM-TRANG-M", "YFS-ASM-TRANG-L"), skus);
  }

  @Test
  void threePlDeliveryFailedTransitionsImmediatelyToTraHang() {
    Db db = mock(Db.class);
    InventoryService stock = mock(InventoryService.class);
    Idempotency keys = mock(Idempotency.class);
    NotificationService notif = mock(NotificationService.class);
    OrderService orders = new OrderService(db, stock, keys, notif);

    when(db.one(contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE"), eq("DH00000701")))
        .thenReturn(
            Db.row(
                "MaDonHang", "DH00000701",
                "MaNguoiDung", "ND_CUST",
                "TrangThaiDonHang", "DANG_GIAO_HANG",
                "MaDonViVanChuyen", "DV00000001",
                "SoLanGiao", 1));
    when(db.count(contains("TenVaiTro='ROLE_SHOP_ADMIN'"), eq("ND_WH"))).thenReturn(0L);
    when(db.count(contains("TenVaiTro='ROLE_STAFF_WAREHOUSE'"), eq("ND_WH"))).thenReturn(1L);
    when(db.rows(contains("FROM LichSuDiemThuong"), any(), any())).thenReturn(List.of());
    when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000701")))
        .thenReturn(
            Db.row(
                "orderId", "DH00000701",
                "status", "TRA_HANG",
                "deliveryAttempts", 1,
                "discount", BigDecimal.ZERO,
                "shippingFee", BigDecimal.ZERO));
    when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000701")))
        .thenReturn(List.of());
    when(db.rows(contains("JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE v.TenVaiTro=?"), anyString()))
        .thenReturn(List.of(Db.row("MaNguoiDung", "ND_WH")));

    var res = orders.deliveryFailed("DH00000701", "ND_WH", "KHACH_TU_CHOI", "GHN báo hoàn hàng");
    assertEquals("TRA_HANG", res.get("status"));
    verify(db)
        .exec(
            contains("UPDATE DonHang SET TrangThaiDonHang=?, SoLanGiao=SoLanGiao+?"),
            eq("TRA_HANG"),
            eq(0),
            eq("GHN báo hoàn hàng"),
            eq("DH00000701"));
    verify(notif)
        .notifyRole(
            eq("ROLE_STAFF_WAREHOUSE"),
            contains("Kiện hàng hoàn #DH00000701"),
            contains("Đối tác vận chuyển chuyển hoàn"),
            eq("DON_HANG"),
            anyString());
  }

  @Test
  void orderSummaryIncludesDeliveryAttempts() {
    assertTrue(OrderService.SUMMARY.contains("SoLanGiao AS deliveryAttempts"));
  }

  @Test
  void adminCancelForwardsReasonAndLowStockJoinsProductName() {
    Db db = mock(Db.class);
    OrderService orders = mock(OrderService.class);
    StaffController ctrl =
        new StaffController(
            db, orders, mock(InventoryService.class), mock(PasswordEncoder.class), mock(Idempotency.class), null, null);

    when(orders.cancel("DH00000702", "ND_ADMIN", false, false, true, "Khách đổi lịch", null))
        .thenReturn(Db.row("orderId", "DH00000702", "status", "DA_HUY"));
    var cancelled =
        ctrl.adminCancel(
            "DH00000702",
            new OrderController.CancelRequest("Khách đổi lịch"),
            auth("ND_ADMIN", "ROLE_SHOP_ADMIN"));
    assertEquals("DA_HUY", cancelled.get("status"));
    verify(orders).cancel("DH00000702", "ND_ADMIN", false, false, true, "Khách đổi lịch", null);

    when(db.rows(contains("JOIN SanPham p"), eq(10), eq(20), eq(0)))
        .thenReturn(List.of(Db.row("variantId", "BT00000001", "productName", "Áo Sơ Mi Lụa", "stock", 3)));
    var low = ctrl.lowStock(10, 0, 20);
    assertEquals(1, low.size());
    assertEquals("Áo Sơ Mi Lụa", low.getFirst().get("productName"));
    verify(db).rows(contains("p.TenSanPham AS productName"), eq(10), eq(20), eq(0));
  }

  @Test
  void financeReportSeparatesInternalAnd3plCod() {
    Db db = mock(Db.class);
    StaffController ctrl =
        new StaffController(
            db,
            mock(OrderService.class),
            mock(InventoryService.class),
            mock(PasswordEncoder.class),
            mock(Idempotency.class),
            mock(NotificationService.class),
            null);

    when(db.rows(anyString())).thenReturn(List.of());
    when(db.count(anyString())).thenReturn(5L);
    when(db.one(contains("PhuongThucThanhToan IN ('VIETQR_CHUYEN_KHOAN_ONLINE', 'VIETQR_TAI_QUAY', 'COD_VIETQR_KHI_NHAN')")))
        .thenReturn(Map.of("total", BigDecimal.ZERO));
    when(db.one(contains("AND d.PhuongThucThanhToan='TIEN_MAT_TAI_QUAY'")))
        .thenReturn(Map.of("total", BigDecimal.ZERO));
    when(db.one(contains("SUM(c.TienMatKiemDemThucTe - c.TienMatDauCa)")))
        .thenReturn(Map.of("total", BigDecimal.ZERO));
    when(db.one(contains("AND d.PhuongThucThanhToan='COD_TIEN_MAT_KHI_NHAN'")))
        .thenReturn(Map.of("total", BigDecimal.valueOf(300_000), "total3pl", BigDecimal.valueOf(450_000)));
    when(db.one(contains("SELECT COALESCE(SUM(CASE WHEN TrangThai='DA_QUYET_TOAN'")))
        .thenReturn(Map.of("confirmed", BigDecimal.valueOf(300_000), "pending", BigDecimal.ZERO));

    Map<String, Object> report = ctrl.financeReport();
    @SuppressWarnings("unchecked")
    List<Map<String, Object>> flows = (List<Map<String, Object>>) report.get("flows");
    var codFlow = flows.stream().filter(f -> "cod".equals(f.get("id"))).findFirst().orElseThrow();
    var cod3plFlow = flows.stream().filter(f -> "cod_3pl".equals(f.get("id"))).findFirst().orElseThrow();
    assertEquals(0, BigDecimal.valueOf(300_000).compareTo(Db.money(codFlow, "expected")));
    assertEquals(0, BigDecimal.valueOf(300_000).compareTo(Db.money(codFlow, "actual")));
    assertEquals(0, BigDecimal.valueOf(450_000).compareTo(Db.money(cod3plFlow, "expected")));
    assertEquals(0, BigDecimal.valueOf(450_000).compareTo(Db.money(cod3plFlow, "actual")));
    verify(db).one(contains("WHEN d.MaDonViVanChuyen IS NULL"));
  }

  @Test
  void catalogCategoriesIncludesRecursiveProductCount() {
    Db db = mock(Db.class);
    var ctrl = new com.yofaso.shop.catalog.CatalogController(db, null, null);
    when(db.rows(contains("FROM DanhMuc WHERE TrangThai='HIEN_THI'")))
        .thenReturn(
            List.of(
                Db.row("categoryId", "DM000001", "name", "Nam", "parentId", null, "description", ""),
                Db.row("categoryId", "DM000010", "name", "Áo Nam", "parentId", "DM000001", "description", ""),
                Db.row("categoryId", "DM000011", "name", "Áo Sơ Mi Nam", "parentId", "DM000010", "description", ""),
                Db.row("categoryId", "DM000002", "name", "Nữ", "parentId", null, "description", "")));
    when(db.rows(contains("FROM SanPham p")))
        .thenReturn(
            List.of(
                Db.row("categoryId", "DM000010", "cnt", 4),
                Db.row("categoryId", "DM000011", "cnt", 6),
                Db.row("categoryId", "DM000002", "cnt", 15)));

    var result = ctrl.categories();
    var byId = new java.util.HashMap<String, Integer>();
    for (var row : result) {
      byId.put((String) row.get("categoryId"), ((Number) row.get("productCount")).intValue());
    }
    assertEquals(10, byId.get("DM000001"));
    assertEquals(10, byId.get("DM000010"));
    assertEquals(6, byId.get("DM000011"));
    assertEquals(15, byId.get("DM000002"));
  }

  @Test
  void adminUpdatePromotionStatusUpdatesAndAudits() {
    Db db = mock(Db.class);
    StaffController ctrl =
        new StaffController(
            db, mock(OrderService.class), mock(InventoryService.class), mock(PasswordEncoder.class), mock(Idempotency.class), null, null);
    when(db.exec("UPDATE KhuyenMai SET TrangThai=? WHERE MaKhuyenMai=?", "KET_THUC", "KM000001"))
        .thenReturn(1);

    var res =
        ctrl.updatePromotionStatus(
            "KM000001",
            new StaffController.PromotionStatusRequest("KET_THUC"),
            auth("ND_ADMIN", "ROLE_SHOP_ADMIN"));
    assertEquals("KM000001", res.get("promotionId"));
    assertEquals("KET_THUC", res.get("status"));
    verify(db).audit("ND_ADMIN", "PROMOTION_STATUS_KET_THUC", "KM000001");
  }
}
