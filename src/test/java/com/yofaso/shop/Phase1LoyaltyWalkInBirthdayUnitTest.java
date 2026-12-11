package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.ai.MediaService;
import com.yofaso.shop.ai.R2Storage;
import com.yofaso.shop.auth.AuthController;
import com.yofaso.shop.auth.AuthService;
import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Idempotency;
import com.yofaso.shop.common.InMemoryEphemeralStore;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.location.LocationService;
import com.yofaso.shop.notification.NotificationService;
import com.yofaso.shop.order.InventoryService;
import com.yofaso.shop.order.OrderController;
import com.yofaso.shop.order.OrderService;
import com.yofaso.shop.order.StaffController;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtEncoder;

/**
 * Unit test bao phủ toàn diện Giai đoạn 1 (Checklist 1.6.3):
 * 1) Đổi điểm thưởng bội số 10 (10 điểm = 1.000đ, trần 500 điểm), 3 ngưỡng VietQR (0đ / 1k–9k / >=10k),
 *    sổ cái LichSuDiemThuong (hủy, giao thất bại, mở lại, trả hàng HOAN_TAT kèm pointShortfall) và tierPoints.
 * 2) Khách vãng lai VT006: tạo nhanh tại POS (xóa voucher chào mừng), chặn login, nâng cấp tại chỗ khi register,
 *    hợp nhất tài khoản khi OAuth gắn SĐT.
 * 3) BIRTHDAY15 cả tháng sinh nhật, cấp lại năm thứ 2 (ON DUPLICATE KEY UPDATE), chặn VT006 & khóa đổi NgaySinh lần 2.
 */
class Phase1LoyaltyWalkInBirthdayUnitTest {

  private static Authentication auth(String userId, String role) {
    return new UsernamePasswordAuthenticationToken(
        userId, null, List.of(new SimpleGrantedAuthority(role)));
  }

  // ==================== 1. LOYALTY REDEMPTION MATH & 3 VIETQR THRESHOLDS ====================

  @Test
  void loyaltyRedemptionEnforcesMultiplesOfTenAndCap500() {
    // 31 điểm -> tối đa 30 điểm (3.000đ), giữ lại 1 điểm lẻ
    assertEquals(30, OrderService.maxRedeemablePoints(31, BigDecimal.valueOf(500_000)));
    // Dưới 10 điểm -> 0 điểm
    assertEquals(0, OrderService.maxRedeemablePoints(9, BigDecimal.valueOf(500_000)));
    // Trần 500 điểm = 50.000đ / hóa đơn
    assertEquals(500, OrderService.maxRedeemablePoints(1200, BigDecimal.valueOf(500_000)));
    // Không vượt tiền hàng sau voucher (45.500đ -> tối đa 450 điểm = 45.000đ)
    assertEquals(450, OrderService.maxRedeemablePoints(500, BigDecimal.valueOf(45_500)));

    // Quote mode (strict=false): làm tròn xuống bội số 10
    assertEquals(30, OrderService.resolveRedeemedPoints(31, BigDecimal.valueOf(500_000), 31, false, false));
    assertEquals(30, OrderService.resolveRedeemedPoints(31, BigDecimal.valueOf(500_000), null, true, false));

    // Create mode (strict=true): chặn gửi số điểm lẻ hoặc vượt số dư
    Problem oddStep = assertThrows(
        Problem.class,
        () -> OrderService.resolveRedeemedPoints(31, BigDecimal.valueOf(500_000), 31, false, true));
    assertEquals(422, oddStep.status);
    assertEquals("LOYALTY_POINTS_STEP_INVALID", oddStep.code);

    Problem insufficient = assertThrows(
        Problem.class,
        () -> OrderService.resolveRedeemedPoints(20, BigDecimal.valueOf(500_000), 30, false, true));
    assertEquals(409, insufficient.status);
    assertEquals("LOYALTY_POINTS_INSUFFICIENT", insufficient.code);
  }

  @Test
  void vietQrThreeThresholdsZeroUnderTenKAndNormal() {
    Db db = mock(Db.class);
    InventoryService stock = mock(InventoryService.class);
    Idempotency keys = mock(Idempotency.class);
    when(keys.existing(anyString(), anyString(), anyString(), any())).thenReturn(null);
    when(keys.resourceId(anyString(), anyString(), anyString(), eq("DH"))).thenReturn("DH00000101");
    when(db.nextId("GD")).thenReturn("GD00000001");
    when(db.one(contains("FROM CaLamViecThuNgan"), eq("ND00000003")))
        .thenReturn(Db.row("MaCaLamViec", "CA000001"));
    when(db.one(contains("FROM NguoiDung WHERE MaNguoiDung=? AND TrangThaiHoatDong='HOAT_DONG' FOR UPDATE"), eq("ND00000027")))
        .thenAnswer(inv -> Db.row("MaNguoiDung", "ND00000027", "HoVaTen", "Nguyễn Vũ Khanh", "SoDienThoai", "0795605214", "DiemTichLuy", 500, "HangThanhVien", "BAC"));
    when(db.one(contains("SELECT DiemTichLuy, HangThanhVien FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE"), eq("ND00000027")))
        .thenAnswer(inv -> Db.row("DiemTichLuy", 0, "HangThanhVien", "BAC"));
    when(db.one(contains("AS netPaid"), eq("DH00000101"))).thenReturn(Db.row("netPaid", BigDecimal.ZERO));
    when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000101")))
        .thenReturn(Db.row("orderId", "DH00000101", "status", "HOAN_TAT", "paymentMethod", "TIEN_MAT_TAI_QUAY", "discount", BigDecimal.valueOf(50_000), "shippingFee", BigDecimal.ZERO));
    when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000101"))).thenReturn(List.of());

    OrderService orders = new OrderService(db, stock, keys);

    // Ngưỡng 1: Đổi 500 điểm phủ 100% đơn 50.000đ -> tổng 0đ -> giữ PTTT nền TIEN_MAT_TAI_QUAY + DA_THANH_TOAN (KHÔNG dùng DIEM_THUONG)
    when(db.one(contains("FROM BienTheSanPham b JOIN SanPham p"), eq("BT_50K")))
        .thenReturn(Db.row("MaBienThe", "BT_50K", "TenSanPham", "Phụ kiện 50K", "TenMau", "Đen", "KichCo", "F",
            "TrangThaiSanPham", "DANG_KINH_DOANH", "TrangThai", "DANG_BAN", "GiaNiemYet", BigDecimal.valueOf(50_000), "SoLuongTonKho", 5));
    var zeroCheckout = new OrderController.Checkout(
        null, List.of(new OrderController.Item("BT_50K", 1)), null, "ND00000027", BigDecimal.ZERO, "VIETQR", null, 500, true);
    orders.create("ND00000003", "key-0vnd", zeroCheckout, true);

    verify(db).exec(
        contains("INSERT INTO DonHang"),
        eq("DH00000101"), eq("ND00000027"), eq("TAI_QUAY_POS"), eq("ND00000003"), eq("CA000001"),
        isNull(), eq("Nguyễn Vũ Khanh"), eq("0795605214"), isNull(),
        eq(BigDecimal.valueOf(50_000)), eq(BigDecimal.ZERO),
        eq("TIEN_MAT_TAI_QUAY"), eq("DA_THANH_TOAN"), eq("HOAN_TAT"), eq(BigDecimal.ZERO), isNull(), any());
    verify(db).exec(contains("INSERT INTO LichSuDiemThuong"), eq("GD00000001"), eq("ND00000027"), eq("DH00000101"), eq("DOI_GIAM_GIA"), eq(-500), eq(0), anyString());

    // Ngưỡng 2: Đơn 55.000đ - đổi 500 điểm (50.000đ) = còn 5.000đ -> chọn VietQR bị chặn 422 VIETQR_MIN_AMOUNT
    when(db.one(contains("FROM BienTheSanPham b JOIN SanPham p"), eq("BT_55K")))
        .thenReturn(Db.row("MaBienThe", "BT_55K", "TenSanPham", "Phụ kiện 55K", "TenMau", "Đen", "KichCo", "F",
            "TrangThaiSanPham", "DANG_KINH_DOANH", "TrangThai", "DANG_BAN", "GiaNiemYet", BigDecimal.valueOf(55_000), "SoLuongTonKho", 5));
    var under10kCheckout = new OrderController.Checkout(
        null, List.of(new OrderController.Item("BT_55K", 1)), null, "ND00000027", BigDecimal.valueOf(5_000), "VIETQR", null, 500, true);
    Problem minQrErr = assertThrows(
        Problem.class,
        () -> orders.create("ND00000003", "key-5k", under10kCheckout, true));
    assertEquals(422, minQrErr.status);
    assertEquals("VIETQR_MIN_AMOUNT", minQrErr.code);

    // Ngưỡng 3: Đơn 60.000đ - đổi 500 điểm (50.000đ) = còn 10.000đ -> VietQR hợp lệ
    when(db.one(contains("FROM BienTheSanPham b JOIN SanPham p"), eq("BT_60K")))
        .thenReturn(Db.row("MaBienThe", "BT_60K", "TenSanPham", "Phụ kiện 60K", "TenMau", "Đen", "KichCo", "F",
            "TrangThaiSanPham", "DANG_KINH_DOANH", "TrangThai", "DANG_BAN", "GiaNiemYet", BigDecimal.valueOf(60_000), "SoLuongTonKho", 5));
    var tenKCheckout = new OrderController.Checkout(
        null, List.of(new OrderController.Item("BT_60K", 1)), null, "ND00000027", BigDecimal.valueOf(10_000), "VIETQR", null, 500, true);
    assertDoesNotThrow(() -> orders.create("ND00000003", "key-10k", tenKCheckout, true));

    // Chặn chọn DIEM_THUONG làm phương thức thanh toán kể cả khi đơn còn tiền > 0đ hay 0đ
    var invalidPointsMethod = new OrderController.Checkout(
        null, List.of(new OrderController.Item("BT_60K", 1)), null, "ND00000027", BigDecimal.ZERO, "DIEM_THUONG", null, 500, true);
    Problem pmErr = assertThrows(
        Problem.class,
        () -> orders.create("ND00000003", "key-points-method-nonzero", invalidPointsMethod, true));
    assertEquals(422, pmErr.status);
    assertEquals("PAYMENT_METHOD_INVALID", pmErr.code);

    var invalidPointsMethodZero = new OrderController.Checkout(
        null, List.of(new OrderController.Item("BT_50K", 1)), null, "ND00000027", BigDecimal.ZERO, "DIEM_THUONG", null, 500, true);
    Problem pmErrZero = assertThrows(
        Problem.class,
        () -> orders.create("ND00000003", "key-points-method-zero", invalidPointsMethodZero, true));
    assertEquals(422, pmErrZero.status);
    assertEquals("PAYMENT_METHOD_INVALID", pmErrZero.code);

    // Đơn online 0đ hoàn toàn do voucher (redeemedPoints = 0) -> DA_THANH_TOAN, SoTienThuHo = 0, KHÔNG gán DIEM_THUONG
    when(keys.resourceId(anyString(), anyString(), eq("key-voucher-zero"), eq("DH"))).thenReturn("DH00000102");
    when(db.one(contains("FROM SoDiaChi"), eq("DC00000001"), eq("ND00000027")))
        .thenReturn(Db.row("TenNguoiNhan", "Nguyễn Vũ Khanh", "SoDienThoaiNhan", "0795605214",
            "SoNhaTenDuong", "48 Cao Thắng", "PhuongXa", "Hải Châu", "TinhThanhPho", "Đà Nẵng"));
    when(db.one(contains("FROM BienTheSanPham b JOIN SanPham p"), eq("BT_1M")))
        .thenReturn(Db.row("MaBienThe", "BT_1M", "TenSanPham", "Áo Khoác 1M", "TenMau", "Đen", "KichCo", "M",
            "TrangThaiSanPham", "DANG_KINH_DOANH", "TrangThai", "DANG_BAN", "GiaNiemYet", BigDecimal.valueOf(1_000_000), "SoLuongTonKho", 5));
    when(db.rows(contains("FROM KhuyenMai WHERE MaPhieuGiamGia=?"), eq("FREEALL")))
        .thenReturn(List.of(Db.row(
            "MaKhuyenMai", "KM000099", "MaPhieuGiamGia", "FREEALL", "TenChuongTrinh", "Giảm 100%",
            "LoaiGiamGia", "PHAN_TRAM", "GiaTriGiam", BigDecimal.valueOf(100),
            "GiaTriDonHangToiThieu", BigDecimal.ZERO, "GiamToiDa", BigDecimal.valueOf(2_000_000),
            "SoLuongDaDung", 0, "SoLuongPhatHanh", 100)));
    when(db.one(startsWith(OrderService.SUMMARY), eq("DH00000102")))
        .thenReturn(Db.row("orderId", "DH00000102", "status", "CHO_XAC_NHAN", "paymentMethod", "COD_TIEN_MAT_KHI_NHAN",
            "paymentStatus", "DA_THANH_TOAN", "discount", BigDecimal.valueOf(1_000_000), "shippingFee", BigDecimal.ZERO));
    when(db.rows(contains("FROM ChiTietDonHang c WHERE c.MaDonHang=?"), eq("DH00000102"))).thenReturn(List.of());
    var voucherZeroCheckout = new OrderController.Checkout(
        "DC00000001", List.of(new OrderController.Item("BT_1M", 1)), "FREEALL", null, null, "COD", null, 0, false);
    orders.create("ND00000027", "key-voucher-zero", voucherZeroCheckout, false);
    verify(db).exec(
        contains("INSERT INTO DonHang"),
        eq("DH00000102"), eq("ND00000027"), eq("ONLINE_APP"), isNull(), isNull(),
        eq("DC00000001"), eq("Nguyễn Vũ Khanh"), eq("0795605214"), anyString(),
        eq(new BigDecimal("1000000.00")), eq(BigDecimal.ZERO),
        eq("COD_TIEN_MAT_KHI_NHAN"), eq("DA_THANH_TOAN"), eq("CHO_XAC_NHAN"), eq(BigDecimal.ZERO), eq("KM000099"), any());
  }

  @Test
  void loyaltyLifecycleHandlesCancelDeliveryFailReopenReturnShortfallAndTierPoints() {
    int[] wallet = {100};
    int[] gdSeq = {0};
    List<Map<String, Object>> ledger = new ArrayList<>();
    // Giả lập đơn DH00000200 đã đổi 30 điểm lúc tạo -> wallet còn 70
    ledger.add(Db.row("MaGiaoDichDiem", "GD00000001", "MaDonHang", "DH00000200", "LoaiGiaoDich", "DOI_GIAM_GIA", "SoDiemThayDoi", -30, "SoDuSau", 70));
    wallet[0] = 70;
    String[] orderStatus = {"CHO_XAC_NHAN"};

    Db db = new Db(null, new InMemoryEphemeralStore()) {
      @Override
      public String nextId(String prefix) {
        return String.format("%s%08d", prefix, ++gdSeq[0] + 1);
      }

      @Override
      public Map<String, Object> one(String sql, Object... args) {
        if (sql.contains("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE")) {
          return Db.row("MaDonHang", "DH00000200", "MaNguoiDung", "ND00000027", "KenhBanHang", "ONLINE_APP",
              "TrangThaiDonHang", orderStatus[0], "PhuongThucThanhToan", "COD_TIEN_MAT_KHI_NHAN",
              "MaNguoiGiaoHang", "ND00000005", "SoLanGiao", 3, "MaQuyetToan", null);
        }
        if (sql.contains("FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE")) {
          return Db.row("DiemTichLuy", wallet[0], "HangThanhVien", "DONG");
        }
        if (sql.contains("AS netPaid")) {
          return Db.row("netPaid", BigDecimal.valueOf(450_000)); // 45 điểm tích lũy
        }
        if (sql.startsWith(OrderService.SUMMARY)) {
          return Db.row("orderId", "DH00000200", "status", orderStatus[0], "discount", BigDecimal.valueOf(3_000), "shippingFee", BigDecimal.ZERO);
        }
        return new LinkedHashMap<>();
      }

      @Override
      public List<Map<String, Object>> rows(String sql, Object... args) {
        if (sql.contains("LoaiGiaoDich IN ('DOI_GIAM_GIA','HOAN_DOI_DIEM')")) {
          int sum = ledger.stream()
              .filter(r -> "DOI_GIAM_GIA".equals(r.get("LoaiGiaoDich")) || "HOAN_DOI_DIEM".equals(r.get("LoaiGiaoDich")))
              .mapToInt(r -> ((Number) r.get("SoDiemThayDoi")).intValue())
              .sum();
          return List.of(Db.row("net", sum));
        }
        if (sql.contains("LoaiGiaoDich IN ('CONG_MUA_HANG','THU_HOI_CONG_DIEM')")) {
          var filtered = ledger.stream()
              .filter(r -> "CONG_MUA_HANG".equals(r.get("LoaiGiaoDich")) || "THU_HOI_CONG_DIEM".equals(r.get("LoaiGiaoDich")))
              .toList();
          return filtered.isEmpty() ? List.of() : List.of(filtered.getLast());
        }
        if (sql.contains("AS pts FROM DonHang d")) {
          // Khách có tổng 120 điểm từ các đơn HOAN_TAT trong quá khứ (dù ví hiện tại có thể = 0)
          return List.of(Db.row("pts", 120));
        }
        return List.of();
      }

      @Override
      public long count(String sql, Object... args) {
        if (sql.contains("ROLE_SHOP_ADMIN")) return 1L;
        return 0L;
      }

      @Override
      public int exec(String sql, Object... args) {
        if (sql.startsWith("UPDATE NguoiDung SET DiemTichLuy=?")) {
          wallet[0] = ((Number) args[0]).intValue();
        } else if (sql.startsWith("INSERT INTO LichSuDiemThuong")) {
          ledger.add(Db.row("MaGiaoDichDiem", args[0], "MaDonHang", args[2], "LoaiGiaoDich", args[3], "SoDiemThayDoi", args[4], "SoDuSau", args[5]));
        } else if (sql.contains("SET TrangThaiDonHang=?")) {
          orderStatus[0] = String.valueOf(args[0]);
        } else if (sql.contains("TrangThaiDonHang='DANG_GIAO_HANG'")) {
          orderStatus[0] = "DANG_GIAO_HANG";
        }
        return 1;
      }
    };

    OrderService orders = new OrderService(db, mock(InventoryService.class), mock(Idempotency.class));

    // A) Hủy đơn (DA_HUY) -> hoàn +30 điểm (wallet: 70 -> 100); gọi lại không hoàn đúp!
    orders.cancel("DH00000200", "ND00000027", true, false, true);
    assertEquals(100, wallet[0]);
    assertEquals(1, ledger.stream().filter(r -> "HOAN_DOI_DIEM".equals(r.get("LoaiGiaoDich"))).count());

    // B) Test reopenDeliveredOrder: đơn đang HOAN_TAT (đổi 30 điểm, cộng 45 điểm -> wallet = 115)
    ledger.clear();
    ledger.add(Db.row("MaGiaoDichDiem", "GD1", "MaDonHang", "DH00000200", "LoaiGiaoDich", "DOI_GIAM_GIA", "SoDiemThayDoi", -30, "SoDuSau", 70));
    ledger.add(Db.row("MaGiaoDichDiem", "GD2", "MaDonHang", "DH00000200", "LoaiGiaoDich", "CONG_MUA_HANG", "SoDiemThayDoi", 45, "SoDuSau", 115));
    wallet[0] = 115;
    orderStatus[0] = "HOAN_TAT";

    orders.reopenDeliveredOrder("DH00000200", "ND00000001", "Bấm nhầm");
    // CHỈ thu hồi 45 điểm đã cộng (115 -> 70), TUYỆT ĐỐI KHÔNG hoàn 30 điểm đổi!
    assertEquals(70, wallet[0]);
    assertEquals(0, ledger.stream().filter(r -> "HOAN_DOI_DIEM".equals(r.get("LoaiGiaoDich"))).count());
    assertEquals(1, ledger.stream().filter(r -> "THU_HOI_CONG_DIEM".equals(r.get("LoaiGiaoDich"))).count());

    // C) Test deliveryFailed chuyển TRA_HANG -> hoàn 30 điểm (70 -> 100), sau đó receive-return không hoàn đúp
    orders.deliveryFailed("DH00000200", "ND00000005", "TU_CHOI_NHAN", "Khách từ chối");
    assertEquals(100, wallet[0]);
    orders.cancel("DH00000200", "ND00000001", false, true, true);
    assertEquals(100, wallet[0]);
    assertEquals(1, ledger.stream().filter(r -> "HOAN_DOI_DIEM".equals(r.get("LoaiGiaoDich"))).count());

    // D) Test trả hàng từ HOAN_TAT khi khách đã tiêu gần hết ví (wallet = 5, đơn đổi 0 điểm, cộng 45 điểm) -> pointShortfall = 40
    ledger.clear();
    ledger.add(Db.row("MaGiaoDichDiem", "GD10", "MaDonHang", "DH00000200", "LoaiGiaoDich", "CONG_MUA_HANG", "SoDiemThayDoi", 45, "SoDuSau", 45));
    wallet[0] = 5;
    orderStatus[0] = "HOAN_TAT";
    Map<String, Object> returnRes = orders.cancel("DH00000200", "ND00000001", false, true, true);
    assertEquals(0, wallet[0]);
    assertEquals(40, ((Number) returnRes.get("pointShortfall")).intValue());

    // E) Test tierPoints tách khỏi ví tiêu điểm: ví = 0 nhưng đơn HOAN_TAT có 120 điểm -> vẫn lên hạng BAC!
    int tierPts = OrderService.computeTierPoints(db, "ND00000027", 0);
    assertEquals(120, tierPts);
    assertEquals("BAC", OrderService.tierForPoints(tierPts, "DONG"));
  }

  // ==================== 2. WALK-IN CUSTOMER (VT006) FULL LIFECYCLE ====================

  @Test
  void walkInCreateDeletesWelcomeVouchersBlocksLoginUpgradesOnRegisterAndMergesOnOAuth() {
    PasswordEncoder encoder = new BCryptPasswordEncoder(4);
    JwtEncoder jwtEncoder = params -> Jwt.withTokenValue("mock-jwt").header("alg", "HS256").claim("sub", "ND00000050").build();

    // 2.1. Tạo nhanh khách vãng lai tại POS -> xóa NguoiDung_KhuyenMai và trả isWalkIn=true
    Db posDb = mock(Db.class);
    when(posDb.rows(contains("WHERE SoDienThoai=? OR SoDienThoai=? FOR UPDATE"), anyString(), anyString())).thenReturn(List.of());
    when(posDb.nextId("ND")).thenReturn("ND00000050");
    when(posDb.count(contains("TenDangNhap=?"), anyString())).thenReturn(0L);
    when(posDb.exec(contains("ROLE_WALK_IN_CUSTOMER"), eq("ND00000050"))).thenReturn(1);
    when(posDb.rows(contains("SELECT v.TenVaiTro FROM VaiTro v"), eq("ND00000050")))
        .thenReturn(List.of(Map.of("TenVaiTro", "ROLE_WALK_IN_CUSTOMER")));

    StaffController staff = new StaffController(
        posDb, mock(OrderService.class), mock(InventoryService.class),
        encoder, mock(Idempotency.class), mock(NotificationService.class), null);
    Map<String, Object> created = staff.createWalkInCustomer(
        new StaffController.WalkInCustomer("Trần Văn Vãng Lai", "+84 905 123 456"),
        auth("ND00000003", "ROLE_STAFF_CASHIER"));
    assertEquals("ND00000050", created.get("userId"));
    assertEquals("0905123456", created.get("phone"));
    assertEquals(true, created.get("isWalkIn"));
    assertEquals(false, created.get("birthdayEligible"));
    verify(posDb).exec(eq("DELETE FROM NguoiDung_KhuyenMai WHERE MaNguoiDung=?"), eq("ND00000050"));

    // 2.2. Chặn đăng nhập tài khoản VT006 thuần (403 WALK_IN_LOGIN_FORBIDDEN)
    Db loginDb = mock(Db.class);
    when(loginDb.ephemeral()).thenReturn(new InMemoryEphemeralStore());
    String rawPass = "WalkInSecret123";
    when(loginDb.rows(contains("WHERE TenDangNhap=? OR LOWER(TRIM(Email))=? OR SoDienThoai=?"), any(), any(), any()))
        .thenReturn(List.of(Db.row("MaNguoiDung", "ND00000050", "MatKhau", encoder.encode(rawPass), "TrangThaiHoatDong", "HOAT_DONG")));
    when(loginDb.rows(contains("SELECT v.TenVaiTro FROM VaiTro v"), eq("ND00000050")))
        .thenReturn(List.of(Map.of("TenVaiTro", "ROLE_WALK_IN_CUSTOMER")));

    AuthService authService = new AuthService(loginDb, encoder, jwtEncoder, null, "");
    Problem walkInLoginErr = assertThrows(Problem.class, () -> authService.login("0905123456", rawPass));
    assertEquals(403, walkInLoginErr.status);
    assertEquals("WALK_IN_LOGIN_FORBIDDEN", walkInLoginErr.code);

    // 2.3. Nâng cấp tại chỗ khi khách vãng lai đăng ký bằng đúng SĐT (giữ nguyên MaNguoiDung & DiemTichLuy)
    Db regDb = mock(Db.class);
    when(regDb.ephemeral()).thenReturn(new InMemoryEphemeralStore());
    when(regDb.one(contains("ROLE_CUSTOMER' FOR UPDATE"))).thenReturn(Map.of("MaVaiTro", "VT002"));
    when(regDb.count(contains("LOWER(TRIM(Email))"), anyString(), anyString())).thenReturn(0L);
    when(regDb.rows(contains("WHERE SoDienThoai=? OR SoDienThoai=? FOR UPDATE"), eq("0905123456"), eq("0905123456")))
        .thenReturn(List.of(Map.of("MaNguoiDung", "ND00000050")));
    when(regDb.rows(contains("SELECT v.TenVaiTro FROM VaiTro v"), eq("ND00000050")))
        .thenReturn(List.of(Map.of("TenVaiTro", "ROLE_WALK_IN_CUSTOMER")));
    when(regDb.count(contains("TenDangNhap=? AND MaNguoiDung<>?"), eq("khachmoi01"), eq("ND00000050"))).thenReturn(0L);
    when(regDb.exec(contains("INSERT INTO NguoiDung_VaiTro"), eq("ND00000050"))).thenReturn(1);
    when(regDb.one(contains("SELECT MatKhau,PhienBanXacThuc FROM NguoiDung"), eq("ND00000050")))
        .thenReturn(Db.row("MatKhau", "hash", "PhienBanXacThuc", 1));
    when(regDb.one(contains("SELECT MaNguoiDung AS userId"), eq("ND00000050")))
        .thenReturn(Db.row("userId", "ND00000050", "username", "khachmoi01", "loyaltyPoints", 85, "membership", "DONG"));

    AuthService regAuth = new AuthService(regDb, encoder, jwtEncoder, null, "");
    Map<String, Object> regRes = regAuth.register(
        new AuthController.Register("khachmoi01", "StrongPass123", "Trần Văn Vãng Lai", "0905123456", "khachmoi@example.com"));
    assertNotNull(regRes.get("accessToken"));
    verify(regDb).exec(contains("UPDATE NguoiDung SET TenDangNhap=?"), eq("khachmoi01"), anyString(), eq("Trần Văn Vãng Lai"), eq("0905123456"), eq("khachmoi@example.com"), isNull(), eq("NU"), eq("ND00000050"));
    verify(regDb).exec(contains("DELETE FROM NguoiDung_VaiTro"), eq("ND00000050"));
    verify(regDb, never()).exec(contains("INSERT INTO NguoiDung("), any());

    // 2.4. Hợp nhất tài khoản OAuth khi gắn SĐT trùng stub VT006
    Db mergeDb = mock(Db.class);
    when(mergeDb.rows(contains("WHERE (SoDienThoai=? OR SoDienThoai=?) AND MaNguoiDung<>? FOR UPDATE"), eq("0905123456"), eq("0905123456"), eq("ND00000099")))
        .thenReturn(List.of(Db.row("MaNguoiDung", "ND00000050", "DiemTichLuy", 60, "HangThanhVien", "DONG")));
    when(mergeDb.rows(contains("SELECT v.TenVaiTro FROM VaiTro v"), eq("ND00000050")))
        .thenReturn(List.of(Map.of("TenVaiTro", "ROLE_WALK_IN_CUSTOMER")));
    when(mergeDb.one(contains("SELECT DiemTichLuy, HangThanhVien FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE"), eq("ND00000099")))
        .thenReturn(Db.row("DiemTichLuy", 50, "HangThanhVien", "DONG"));

    AuthService mergeAuth = new AuthService(mergeDb, encoder, jwtEncoder, null, "");
    assertTrue(mergeAuth.mergeWalkInStubForPhone("ND00000099", "0905123456", true));
    verify(mergeDb).exec(eq("UPDATE DonHang SET MaNguoiDung=? WHERE MaNguoiDung=?"), eq("ND00000099"), eq("ND00000050"));
    verify(mergeDb).exec(eq("UPDATE LichSuDiemThuong SET MaNguoiDung=? WHERE MaNguoiDung=?"), eq("ND00000099"), eq("ND00000050"));
    verify(mergeDb).exec(eq("DELETE FROM NguoiDung WHERE MaNguoiDung=?"), eq("ND00000050"));
    // 50 + 60 = 110 điểm -> tự động nâng hạng BAC!
    verify(mergeDb).exec(eq("UPDATE NguoiDung SET DiemTichLuy=?, HangThanhVien=? WHERE MaNguoiDung=?"), eq(110), eq("BAC"), eq("ND00000099"));
  }

  // ==================== 3. BIRTHDAY15 FULL MONTH, YEARLY RESET & LOCKED DOB ====================

  @Test
  void birthday15WorksAllBirthMonthUsesUpsertForYear2AndBlocksSecondDobEdit() {
    Db db = mock(Db.class);
    OrderService orders = new OrderService(db, mock(InventoryService.class), mock(Idempotency.class));

    LocalDate today = LocalDate.now();
    LocalDate sameMonthDifferentDay = today.withDayOfMonth(today.getDayOfMonth() == 1 ? 2 : 1);
    LocalDate otherMonth = today.plusMonths(2);

    when(db.one(contains("FROM BienTheSanPham"), eq("BT00000001")))
        .thenReturn(Db.row("price", BigDecimal.valueOf(1_000_000)));
    when(db.rows(contains("SELECT DiemTichLuy FROM NguoiDung"), anyString()))
        .thenReturn(List.of(Db.row("DiemTichLuy", 0)));
    when(db.rows(contains("FROM KhuyenMai WHERE MaPhieuGiamGia=?"), eq("BIRTHDAY15")))
        .thenReturn(List.of(Db.row(
            "MaKhuyenMai", "KM000010", "MaPhieuGiamGia", "BIRTHDAY15", "TenChuongTrinh", "Ưu đãi tháng sinh nhật",
            "LoaiGiamGia", "PHAN_TRAM", "GiaTriGiam", BigDecimal.valueOf(15),
            "GiaTriDonHangToiThieu", BigDecimal.ZERO, "GiamToiDa", BigDecimal.valueOf(150_000),
            "SoLuongDaDung", 0, "SoLuongPhatHanh", 1000)));

    // 3.1. Khách ROLE_CUSTOMER cùng tháng sinh nhật (khác ngày!) -> hợp lệ, giảm 15% cap 150.000đ
    when(db.count(contains("vt.TenVaiTro='ROLE_CUSTOMER'"), eq("ND_CUST"))).thenReturn(1L);
    when(db.rows(contains("SELECT NgaySinh FROM NguoiDung"), eq("ND_CUST")))
        .thenReturn(List.of(Db.row("NgaySinh", java.sql.Date.valueOf(sameMonthDifferentDay))));
    when(db.count(contains("YEAR(NgayTao)=YEAR(CURRENT_DATE)"), eq("ND_CUST"), eq("BIRTHDAY15"))).thenReturn(0L);

    var quoteOk = orders.quoteOrder("ND_CUST", List.of(new OrderController.Item("BT00000001", 1)), "BIRTHDAY15", null, false, false);
    assertEquals(0, BigDecimal.valueOf(150_000).compareTo((BigDecimal) quoteOk.get("voucherDiscount")));
    assertNull(quoteOk.get("voucherWarning"));

    // 3.2. Khách khác tháng sinh nhật -> không áp dụng & cảnh báo
    when(db.count(contains("vt.TenVaiTro='ROLE_CUSTOMER'"), eq("ND_OTHER_MONTH"))).thenReturn(1L);
    when(db.rows(contains("SELECT NgaySinh FROM NguoiDung"), eq("ND_OTHER_MONTH")))
        .thenReturn(List.of(Db.row("NgaySinh", java.sql.Date.valueOf(otherMonth))));
    var quoteWrongMonth = orders.quoteOrder("ND_OTHER_MONTH", List.of(new OrderController.Item("BT00000001", 1)), "BIRTHDAY15", null, false, false);
    assertEquals(0, BigDecimal.ZERO.compareTo((BigDecimal) quoteWrongMonth.get("voucherDiscount")));
    assertNotNull(quoteWrongMonth.get("voucherWarning"));

    // 3.3. Khách vãng lai VT006 -> bị chặn dùng BIRTHDAY15
    when(db.count(contains("vt.TenVaiTro='ROLE_CUSTOMER'"), eq("ND_WALKIN"))).thenReturn(0L);
    var quoteWalkIn = orders.quoteOrder("ND_WALKIN", List.of(new OrderController.Item("BT00000001", 1)), "BIRTHDAY15", null, false, false);
    assertEquals(0, BigDecimal.ZERO.compareTo((BigDecimal) quoteWalkIn.get("voucherDiscount")));
    assertNotNull(quoteWalkIn.get("voucherWarning"));

    // 3.4. checkAndGrantBirthdayVoucher dùng ON DUPLICATE KEY UPDATE (không crash năm thứ 2) & chỉ kiểm tra MONTH
    AuthService authSvc = new AuthService(db, mock(PasswordEncoder.class), mock(JwtEncoder.class), null, "");
    authSvc.checkAndGrantBirthdayVoucher("ND_CUST");
    verify(db).exec(
        argThat(sql -> sql.contains("MONTH(u.NgaySinh) = MONTH(CURRENT_DATE)")
            && !sql.contains("DAY(u.NgaySinh)")
            && sql.contains("ON DUPLICATE KEY UPDATE")
            && sql.contains("ROLE_CUSTOMER")),
        eq("ND_CUST"));

    // 3.5. PATCH /me chặn đổi NgaySinh lần 2 (422 BIRTHDAY_LOCKED)
    Db profileDb = mock(Db.class);
    when(profileDb.one(contains("SELECT Email, NgaySinh FROM NguoiDung"), eq("ND_CUST")))
        .thenReturn(Db.row("Email", "cust@example.com", "NgaySinh", java.sql.Date.valueOf(LocalDate.of(2004, 11, 9))));
    AuthController authCtrl = new AuthController(
        mock(AuthService.class), profileDb, mock(LocationService.class), mock(MediaService.class), mock(R2Storage.class));

    Problem dobLocked = assertThrows(
        Problem.class,
        () -> authCtrl.profile(
            auth("ND_CUST", "ROLE_CUSTOMER"),
            new AuthController.Profile("Nguyễn Vũ Khanh", null, null, null, LocalDate.of(2004, 12, 1), "NAM")));
    assertEquals(422, dobLocked.status);
    assertEquals("BIRTHDAY_LOCKED", dobLocked.code);
  }

  @Test
  @SuppressWarnings("unchecked")
  void prefixMapHas25EntriesAndSchemaGuardHandlesWindowsLowercaseTables() throws Exception {
    assertEquals(27, Db.PREFIX_MAP.size());
    for (String p : List.of("QT", "GD", "HL", "KK", "PA", "TC", "DV")) {
      assertNotNull(Db.PREFIX_MAP.get(p), "Thiếu prefix " + p);
      assertEquals(8, Db.PREFIX_MAP.get(p).digits(), "Prefix " + p + " phải dùng 8 chữ số");
    }

    var mapper = tools.jackson.databind.json.JsonMapper.builder().build();
    Map<String, List<String>> expected;
    try (var in = new org.springframework.core.io.ClassPathResource("db/erd-columns.json").getInputStream()) {
      expected = mapper.readValue(in, Map.class);
    }
    assertEquals(30, expected.size());
    assertTrue(expected.containsKey("PhieuThuChiCa"));
    assertTrue(expected.containsKey("DonViVanChuyen"));
    assertFalse(expected.containsKey("TepPhuongTien"));

    // Mô phỏng MySQL trên Windows (lower_case_table_names=1 trả về tên bảng chữ thường)
    List<Map<String, Object>> lowercaseRows = new ArrayList<>();
    expected.forEach((tbl, cols) -> {
      for (String col : cols) {
        lowercaseRows.add(Db.row("TABLE_NAME", tbl.toLowerCase(Locale.ROOT), "COLUMN_NAME", col));
      }
    });
    Db db = mock(Db.class);
    when(db.rows(contains("information_schema.COLUMNS"))).thenReturn(lowercaseRows);
    var guard = new com.yofaso.shop.config.SchemaGuard(db, mapper);
    assertDoesNotThrow(() -> guard.run(null));

    // Khi thiếu 1 bảng mới trên Windows MySQL, báo lỗi chỉ nêu đúng bảng thiếu, không báo [Thừa bảng: ...] giả
    List<Map<String, Object>> missingOne = lowercaseRows.stream()
        .filter(r -> !"quyettoancod".equals(r.get("TABLE_NAME")))
        .toList();
    when(db.rows(contains("information_schema.COLUMNS"))).thenReturn(missingOne);
    IllegalStateException ex = assertThrows(IllegalStateException.class, () -> guard.run(null));
    assertTrue(ex.getMessage().contains("[Thiếu bảng: QuyetToanCOD]"));
    assertFalse(ex.getMessage().contains("[Thừa bảng:"));
  }

  @Test
  void listPromotionsUsesRealDbUsagePercentAndWalletCollection() {
    Db db = mock(Db.class);
    when(db.rows(contains("FROM KhuyenMai WHERE TrangThai='DANG_DIEN_RA'")))
        .thenReturn(List.of(
            Db.row(
                "promotionId", "KM000001", "code", "YOFASO10", "name", "Ưu đãi 10%",
                "type", "PHAN_TRAM", "value", BigDecimal.TEN, "minimumTotal", BigDecimal.valueOf(300_000),
                "maxDiscount", BigDecimal.valueOf(100_000), "quantity", 500, "usedCount", 0,
                "startsAt", "2026-01-01 00:00:00", "expiresAt", "2027-12-31 23:59:59", "status", "DANG_DIEN_RA"),
            Db.row(
                "promotionId", "KM000008", "code", "FREESHIP", "name", "Freeship",
                "type", "MIEN_PHI_VAN_CHUYEN", "value", BigDecimal.valueOf(30_000), "minimumTotal", BigDecimal.valueOf(500_000),
                "maxDiscount", BigDecimal.valueOf(30_000), "quantity", 1000, "usedCount", 200,
                "startsAt", "2026-01-01 00:00:00", "expiresAt", "2027-12-31 23:59:59", "status", "DANG_DIEN_RA")));
    when(db.rows(contains("SELECT HangThanhVien, NgaySinh FROM NguoiDung"), eq("ND00000011")))
        .thenReturn(List.of(Db.row("HangThanhVien", "DONG", "NgaySinh", null)));
    when(db.count(contains("vt.TenVaiTro='ROLE_CUSTOMER'"), eq("ND00000011"))).thenReturn(1L);
    when(db.count(contains("FROM DonHang WHERE MaNguoiDung=?"), eq("ND00000011"))).thenReturn(0L);
    when(db.count(contains("FROM PhienThuDoAo"), eq("ND00000011"))).thenReturn(0L);
    when(db.rows(contains("SELECT MaKhuyenMai, MaDonHang, TrangThaiDonHang"), eq("ND00000011")))
        .thenReturn(List.of());
    when(db.rows(contains("FROM NguoiDung_KhuyenMai"), eq("ND00000011")))
        .thenReturn(List.of(Db.row("MaKhuyenMai", "KM000008", "TrangThai", "CHUA_DUNG", "NgayThuThap", "2026-12-07 04:41:37")));

    OrderService orders = new OrderService(db, mock(InventoryService.class), mock(Idempotency.class));
    var promos = orders.listPromotions("ONLINE", "ND00000011", null);
    assertEquals(2, promos.size());

    var yofaso10 = promos.stream().filter(p -> "YOFASO10".equals(p.get("code"))).findFirst().orElseThrow();
    assertEquals(0, yofaso10.get("usedPercent"));
    assertEquals(false, yofaso10.get("used"));
    assertEquals(false, yofaso10.get("collected"));
    assertEquals(true, yofaso10.get("eligible"));
    assertNull(yofaso10.get("usedOrderId"));

    var freeship = promos.stream().filter(p -> "FREESHIP".equals(p.get("code"))).findFirst().orElseThrow();
    assertEquals(20, freeship.get("usedPercent"));
    assertEquals(false, freeship.get("used"));
    assertEquals(true, freeship.get("collected"));
    assertEquals("CHUA_DUNG", freeship.get("walletStatus"));

    // Test POST /promotions/{code}/collect writes to NguoiDung_KhuyenMai
    when(db.rows(contains("WHERE UPPER(MaPhieuGiamGia)=?"), eq("YOFASO10")))
        .thenReturn(List.of(Db.row("MaKhuyenMai", "KM000001", "MaPhieuGiamGia", "YOFASO10", "SoLuongPhatHanh", 500, "SoLuongDaDung", 0)));
    var collected = orders.collectPromotion("ND00000011", "yofaso10");
    assertEquals(true, collected.get("collected"));
    assertEquals("YOFASO10", collected.get("code"));
    verify(db).exec(contains("INSERT IGNORE INTO NguoiDung_KhuyenMai"), eq("ND00000011"), eq("KM000001"));
  }
}
