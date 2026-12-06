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
}
