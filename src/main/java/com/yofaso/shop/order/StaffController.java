package com.yofaso.shop.order;

import com.yofaso.shop.auth.*;
import com.yofaso.shop.catalog.CatalogService;
import com.yofaso.shop.common.*;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.util.*;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

/** Portal nhân sự; quyền theo từng nghiệp vụ, không mở chung một API admin cho mọi staff. */
@RestController
@RequestMapping("/api/v1")
public class StaffController {
  public record Adjustment(
      @NotBlank @Size(max = 20) String variantId,
      @Min(-100000) @Max(100000) int delta,
      @NotBlank @Size(max = 255) String reason,
      @Pattern(regexp = "NHAP_KHO_BO_SUNG") String type) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record Assignment(
      @Size(max = 20) String shipperId,
      @Size(max = 20) String carrierId,
      @Size(max = 60) String externalTrackingCode) {
    public Assignment(String shipperId) {
      this(shipperId, null, null);
    }
  }

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record ReceiveReturnRequest(
      Boolean restock,
      @Size(max = 255) String reason,
      @Pattern(regexp = "^$|^(TIEN_MAT|CHUYEN_KHOAN)$") String refundMethod) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record CashMovementRequest(
      @NotBlank @Pattern(regexp = "THU|CHI") String type,
      @NotBlank @Pattern(regexp = "BO_SUNG_TIEN_LE|NOP_KET_TONG|CHI_VAN_HANH|KHAC") String category,
      @NotNull @DecimalMin("1") @Digits(integer = 10, fraction = 2) BigDecimal amount,
      @NotBlank @Size(max = 255) String reason) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record PosOrderEdit(
      @Size(max = 100) String recipientName,
      @Pattern(regexp = "^$|^[0-9+\\s.\\-()]{9,20}$") String phone,
      @Pattern(regexp = "^$|^(TIEN_MAT_TAI_QUAY|VIETQR_TAI_QUAY)$") String paymentMethod,
      @Size(max = 100) String transactionRef,
      @NotBlank @Size(max = 255) String reason) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record CarrierRequest(
      @NotBlank @Size(max = 120) String name,
      @NotBlank @Pattern(regexp = "NOI_TINH|LIEN_TINH|TOAN_QUOC") String serviceType,
      @Size(max = 20) String contactPhone,
      @Size(max = 255) String trackingUrlTemplate,
      Boolean active) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record CarrierStatusRequest(@NotNull Boolean active) {}

  public record PaymentConfirmation(@NotBlank @Size(max = 100) String transactionRef) {}

  public record RefundConfirmation(
      @Size(max = 100) String transactionRef,
      @Size(max = 255) String note) {}

  public record MistakeReport(@Size(max = 255) String reason) {}

  public record SettleRequest(
      @Pattern(regexp = "TIEN_MAT|CHUYEN_KHOAN|CASH|BANK_TRANSFER") String method,
      @Size(max = 100) String transferRef,
      @Size(max = 255) String note,
      @Size(max = 100) List<@Size(max = 20) String> orderIds) {}

  public record SettlementDecision(
      @Pattern(regexp = "TIEN_MAT|CHUYEN_KHOAN|CASH|BANK_TRANSFER") String method,
      @Size(max = 100) String transferRef,
      @Size(max = 255) String note) {}

  public record DamagedResolution(
      @NotBlank @Pattern(regexp = "PHUC_HOI_TON_KHO|DA_THANH_LY|DA_XUAT_HUY") String action,
      @DecimalMin("0") BigDecimal recoveredAmount,
      @NotBlank @Size(max = 255) String note) {}

  public record UpdateOrder(
      @Size(max = 150) String recipientName,
      @Size(max = 20) String phone,
      @Size(max = 255) String address,
      @Size(max = 255) String note,
      @Pattern(regexp = "CHO_XAC_NHAN|DANG_DONG_GOI|DANG_GIAO_HANG|HOAN_TAT|DA_HUY|TRA_HANG") String status) {}

  public record ShiftMoney(
      @NotNull @DecimalMin("0") @Digits(integer = 10, fraction = 2) BigDecimal amount,
      @Size(max = 1000) String note) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record Staff(
      @Valid @NotNull AuthController.Register account,
      @NotEmpty @Size(max = 5) List<@Pattern(regexp = "VT00[1-5]") String> roleIds,
      @Size(max = 255) String serviceAreas) {
    public Staff(AuthController.Register account, List<String> roleIds) {
      this(account, roleIds, null);
    }
  }

  public record Roles(
      @NotEmpty @Size(max = 5) List<@Pattern(regexp = "VT00[1-5]") String> roleIds) {}

  public record AccountStatus(
      @NotNull @Pattern(regexp = "HOAT_DONG|KHOA_TAM_THOI") String status) {}

  public record WalkInCustomer(
      @NotBlank @Size(min = 2, max = 100) String fullName,
      @NotBlank @Pattern(regexp = "[0-9+\\s.\\-()]{9,20}") String phone) {}

  public record Promotion(
      @NotBlank @Pattern(regexp = "[A-Z0-9_-]{3,50}") String code,
      @NotBlank @Size(max = 150) String name,
      @NotNull @Pattern(regexp = "PHAN_TRAM|TIEN_MAT_TRUC_TIEP|MIEN_PHI_VAN_CHUYEN") String type,
      @NotNull @DecimalMin("0") BigDecimal value,
      @NotNull @DecimalMin("0") BigDecimal minimumTotal,
      @DecimalMin("0") BigDecimal maxDiscount,
      @Min(1) int quantity,
      @NotNull java.time.Instant startsAt,
      @NotNull java.time.Instant endsAt) {}

  private static final String SETTLEMENT_SELECT =
      "SELECT q.MaQuyetToan AS id, q.MaNhanVienGiaoVan AS shipperId, "
          + "COALESCE(sh.HoVaTen, q.MaNhanVienGiaoVan) AS shipperName, "
          + "COALESCE(sh.SoDienThoai, '') AS shipperPhone, "
          + "q.MaCaLamViec AS shiftId, q.TongTienNop AS amount, "
          + "q.DanhSachDonHang AS orderIdsJson, q.PhuongThucNop AS method, "
          + "COALESCE(q.MaGiaoDichChuyenKhoan, '') AS transferRef, "
          + "COALESCE(q.GhiChu, '') AS note, q.TrangThai AS status, "
          + "q.MaNguoiXuLy AS handlerId, COALESCE(hd.HoVaTen, '') AS handlerName, "
          + "q.LyDoTuChoi AS rejectReason, q.ThoiGianXuLy AS handledAt, "
          + "q.ThoiGianTao AS createdAt "
          + "FROM QuyetToanCOD q "
          + "LEFT JOIN NguoiDung sh ON sh.MaNguoiDung = q.MaNhanVienGiaoVan "
          + "LEFT JOIN NguoiDung hd ON hd.MaNguoiDung = q.MaNguoiXuLy";

  private static final String DAMAGED_SELECT =
      "SELECT k.MaHangLoi AS id, k.MaDonHang AS orderId, k.MaBienThe AS variantId, "
          + "COALESCE(bt.MaQuanLyHangHoa, '') AS sku, "
          + "COALESCE(s.TenSanPham, 'Sản phẩm') AS productName, "
          + "COALESCE(bt.TenMau, '') AS colorName, COALESCE(bt.KichCo, '') AS size, "
          + "k.SoLuong AS quantity, k.TrangThaiXuLy AS disposition, "
          + "k.SoTienThuHoi AS recoveredAmount, COALESCE(k.GhiChu, '') AS note, "
          + "COALESCE(k.GhiChu, '') AS resolutionNote, "
          + "k.MaNguoiGhiNhan AS recordedBy, "
          + "COALESCE(u1.HoVaTen, k.MaNguoiGhiNhan, '') AS recordedByName, "
          + "k.MaNguoiXuLy AS resolvedBy, "
          + "COALESCE(u2.HoVaTen, k.MaNguoiXuLy, '') AS resolvedByName, "
          + "k.ThoiGianGhiNhan AS recordedAt, k.ThoiGianXuLy AS resolvedAt "
          + "FROM KhoHangLoi k "
          + "LEFT JOIN BienTheSanPham bt ON bt.MaBienThe = k.MaBienThe "
          + "LEFT JOIN SanPham s ON s.MaSanPham = bt.MaSanPham "
          + "LEFT JOIN NguoiDung u1 ON u1.MaNguoiDung = k.MaNguoiGhiNhan "
          + "LEFT JOIN NguoiDung u2 ON u2.MaNguoiDung = k.MaNguoiXuLy";

  private final Db db;
  private final OrderService orders;
  private final InventoryService stock;
  private final Idempotency keys;
  private final PasswordEncoder passwords;
  private final com.yofaso.shop.notification.NotificationService notifications;
  private final com.yofaso.shop.ai.MediaService media;
  private final tools.jackson.databind.json.JsonMapper json =
      tools.jackson.databind.json.JsonMapper.builder().build();

  public StaffController(
      Db db,
      OrderService orders,
      InventoryService stock,
      PasswordEncoder passwords,
      Idempotency keys,
      com.yofaso.shop.notification.NotificationService notifications) {
    this(db, orders, stock, passwords, keys, notifications, null);
  }

  /** Nhận các service dùng lại giữa POS, kho, admin, lưu trữ R2 và thông báo đa kênh. */
  @org.springframework.beans.factory.annotation.Autowired
  public StaffController(
      Db db,
      OrderService orders,
      InventoryService stock,
      PasswordEncoder passwords,
      Idempotency keys,
      com.yofaso.shop.notification.NotificationService notifications,
      com.yofaso.shop.ai.MediaService media) {
    this.db = db;
    this.orders = orders;
    this.stock = stock;
    this.keys = keys;
    this.passwords = passwords;
    this.notifications = notifications;
    this.media = media;
  }

  /** Danh sách quyền có sẵn; quyền mới cần có chính sách endpoint tương ứng. */
  @GetMapping("/admin/roles")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public List<Map<String, Object>> roles() {
    return db.rows("SELECT MaVaiTro AS roleId,TenVaiTro AS name,TenHienThi AS label FROM VaiTro");
  }

  /** Tài khoản nhân sự do chủ shop tạo; không dùng endpoint đăng ký để tự nhận role. */
  @PostMapping("/admin/users")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  @ResponseStatus(org.springframework.http.HttpStatus.CREATED)
  public Map<String, Object> staff(@Valid @RequestBody Staff b, Authentication a) {
    var u = b.account();
    String email=com.yofaso.shop.auth.AccountEmail.reserve(db,u.email(),"");
    AuthService.validatePassword(u.password());
    String id = Db.id("ND");
    String cleanAreas = b.serviceAreas() == null ? "" : b.serviceAreas().trim();
    db.exec(
        "INSERT INTO NguoiDung(MaNguoiDung,TenDangNhap,MatKhau,HoVaTen,SoDienThoai,Email,KhuVucPhuTrach)"
            + " VALUES(?,?,?,?,?,?,?)",
        id,
        u.username(),
        passwords.encode(u.password()),
        u.fullName()==null || u.fullName().isBlank() ? u.username() : u.fullName(),
        u.phone(),
        email,
        cleanAreas.isBlank() ? null : cleanAreas);
    for (String role : new HashSet<>(b.roleIds()))
      db.exec("INSERT INTO NguoiDung_VaiTro(MaNguoiDung,MaVaiTro) VALUES(?,?)", id, role);
    db.audit(a.getName(), "STAFF_CREATE", id);
    return Map.of("userId", id);
  }

  /** Danh sách user cho quản trị: hỗ trợ lọc role (CUSTOMER / WALK_IN / ALL_CUSTOMERS / STAFF / ALL), kèm địa chỉ mặc định và phân quyền; không lộ password. */
  @GetMapping("/admin/users")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public List<Map<String, Object>> users(
      @RequestParam(required = false) String role,
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "100") int size) {
    String whereClause = "";
    if ("CUSTOMER".equalsIgnoreCase(role)) {
      whereClause = " WHERE EXISTS (SELECT 1 FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=u.MaNguoiDung AND v.TenVaiTro='ROLE_CUSTOMER')";
    } else if ("WALK_IN".equalsIgnoreCase(role)) {
      whereClause = " WHERE EXISTS (SELECT 1 FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=u.MaNguoiDung AND v.TenVaiTro='ROLE_WALK_IN_CUSTOMER')";
    } else if ("ALL_CUSTOMERS".equalsIgnoreCase(role)) {
      whereClause = " WHERE EXISTS (SELECT 1 FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=u.MaNguoiDung AND v.TenVaiTro IN ('ROLE_CUSTOMER','ROLE_WALK_IN_CUSTOMER'))";
    } else if ("STAFF".equalsIgnoreCase(role)) {
      whereClause = " WHERE EXISTS (SELECT 1 FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=u.MaNguoiDung AND (v.TenVaiTro LIKE 'ROLE_STAFF_%' OR v.TenVaiTro='ROLE_SHOP_ADMIN'))";
    }

    var list = db.rows(
        "SELECT u.MaNguoiDung AS userId, u.TenDangNhap AS username, u.HoVaTen AS fullName, "
            + "u.SoDienThoai AS phone, u.Email AS email, u.AnhDaiDien AS avatar, "
            + "u.DiemTichLuy AS points, u.HangThanhVien AS membership, u.NgaySinh AS dateOfBirth, "
            + "u.GioiTinh AS gender, u.TrangThaiHoatDong AS status, u.KhuVucPhuTrach AS serviceAreas, u.NgayTao AS createdAt, "
            + "dc.SoNhaTenDuong AS street, dc.PhuongXa AS ward, dc.TinhThanhPho AS city "
            + "FROM NguoiDung u "
            + "LEFT JOIN SoDiaChi dc ON dc.MaNguoiDung=u.MaNguoiDung AND dc.LaMacDinh=1"
            + whereClause
            + " ORDER BY u.MaNguoiDung LIMIT ? OFFSET ?",
        size,
        Db.offset(page, size));

    for (var u : list) {
      String uid = Db.text(u, "userId");
      var roles = db.rows(
          "SELECT v.MaVaiTro AS roleId, v.TenVaiTro AS name, v.TenHienThi AS label "
              + "FROM VaiTro v JOIN NguoiDung_VaiTro r ON r.MaVaiTro=v.MaVaiTro WHERE r.MaNguoiDung=?",
          uid);
      u.put("roles", roles);

      // Ghép chuỗi địa chỉ hoàn chỉnh từ SoNhaTenDuong, PhuongXa, TinhThanhPho
      String street = Db.text(u, "street");
      String ward = Db.text(u, "ward");
      String city = Db.text(u, "city");
      List<String> parts = new ArrayList<>();
      if (!street.isBlank()) parts.add(street);
      if (!ward.isBlank()) parts.add(ward);
      if (!city.isBlank()) parts.add(city);
      u.put("address", String.join(", ", parts));
    }
    return list;
  }

  /** Xóa hoặc vô hiệu hóa tài khoản nhân sự; bảo toàn dữ liệu nếu đã có lịch sử đơn/ca/quyết toán/kiểm kê. */
  @DeleteMapping("/admin/users/{id}")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> deleteUser(@PathVariable String id, Authentication a) {
    Problem.require(
        !id.equals(a.getName()),
        409,
        "SELF_CHANGE_FORBIDDEN",
        "Không thể xóa tài khoản admin đang đăng nhập.");
    var user = db.one("SELECT MaNguoiDung FROM NguoiDung WHERE MaNguoiDung=?", id);
    Problem.require(!user.isEmpty(), 404, "NOT_FOUND", "Không tìm thấy người dùng.");

    long ordersCount = db.count("SELECT COUNT(*) FROM DonHang WHERE MaThuNgan=? OR MaNguoiGiaoHang=? OR MaNguoiDung=?", id, id, id);
    long shiftsCount = db.count("SELECT COUNT(*) FROM CaLamViecThuNgan WHERE MaThuNgan=?", id);
    long codCount = db.count("SELECT COUNT(*) FROM QuyetToanCOD WHERE MaNhanVienGiaoVan=? OR MaNguoiXuLy=?", id, id);
    long auditCount = db.count("SELECT COUNT(*) FROM PhieuKiemKeKho WHERE MaNguoiLap=? OR MaNguoiDuyet=?", id, id);

    if (ordersCount > 0 || shiftsCount > 0 || codCount > 0 || auditCount > 0) {
      db.exec("UPDATE NguoiDung SET TrangThaiHoatDong='KHOA_TAM_THOI' WHERE MaNguoiDung=?", id);
      db.bumpAuthVersion(id);
      db.audit(a.getName(), "USER_LOCK_RETAIN_DATA", id);
      return Map.of("deleted", false, "locked", true, "message", "Tài khoản có dữ liệu lịch sử đơn hàng, ca làm việc hoặc chứng từ nên hệ thống đã tự động khóa bảo toàn.");
    }

    db.exec("DELETE FROM LienKetDangNhap WHERE MaNguoiDung=?", id);
    db.exec("DELETE FROM NguoiDung_VaiTro WHERE MaNguoiDung=?", id);
    db.exec("DELETE FROM SoDiaChi WHERE MaNguoiDung=?", id);
    db.exec("DELETE FROM NguoiDung_KhuyenMai WHERE MaNguoiDung=?", id);
    db.exec("DELETE FROM NguoiDung WHERE MaNguoiDung=?", id);
    db.bumpAuthVersion(id);
    db.audit(a.getName(), "USER_DELETE", id);
    return Map.of("deleted", true);
  }

  /** Đổi role và vô hiệu token cũ; không cho admin tự tước quyền của mình. */
  @PutMapping("/admin/users/{id}/roles")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> grant(
      @PathVariable String id, @Valid @RequestBody Roles b, Authentication a) {
    // Cùng thứ tự khóa role → user với writer email để tránh vòng chờ khi grant CUSTOMER.
    db.one("SELECT MaVaiTro FROM VaiTro WHERE TenVaiTro='ROLE_CUSTOMER' FOR UPDATE");
    Problem.require(
        !id.equals(a.getName()),
        409,
        "SELF_CHANGE_FORBIDDEN",
        "Không tự đổi quyền admin hiện tại.");
    db.one("SELECT MaNguoiDung FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE", id);
    db.exec("DELETE FROM NguoiDung_VaiTro WHERE MaNguoiDung=?", id);
    for (String r : new HashSet<>(b.roleIds()))
      db.exec("INSERT INTO NguoiDung_VaiTro(MaNguoiDung,MaVaiTro) VALUES(?,?)", id, r);

    db.bumpAuthVersion(id);
    db.audit(a.getName(), "USER_ROLES", id);
    return Map.of("updated", true);
  }

  /** Khóa tài khoản có hiệu lực ngay vì JWT kiểm tra lại DB mỗi request. */
  @PatchMapping("/admin/users/{id}/status")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> status(
      @PathVariable String id, @Valid @RequestBody AccountStatus b, Authentication a) {
    Problem.require(
        !id.equals(a.getName()),
        409,
        "SELF_CHANGE_FORBIDDEN",
        "Không tự khóa tài khoản admin đang dùng.");
    Problem.require(
        db.exec(
                "UPDATE NguoiDung SET TrangThaiHoatDong=? WHERE"
                    + " MaNguoiDung=?",
                b.status(),
                id)
            == 1,
        404,
        "NOT_FOUND",
        "Không có tài khoản.");
    db.bumpAuthVersion(id);
    db.audit(a.getName(), "USER_STATUS", id);
    return Map.of("updated", true);
  }

  /** Tra barcode/SKU/MaBienThe/MaSanPham nội bộ có vị trí kệ và ảnh sản phẩm. */
  @GetMapping("/staff/variants/by-sku")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER','STAFF_WAREHOUSE')")
  public Map<String, Object> barcode(@RequestParam String sku) {
    String clean = sku == null ? "" : sku.trim();
    String selectSql =
        "SELECT b.MaBienThe AS variantId,b.MaSanPham AS productId,b.MaQuanLyHangHoa AS sku,b.KichCo AS size,"
            + "b.TenMau AS colorName,b.MaMauSac AS colors,b.GiaNiemYet AS price,b.GiaKhuyenMai AS salePrice,"
            + "b.SoLuongTonKho AS stock,b.ViTriGiaKe AS shelf,b.TrangThai AS status,"
            + "p.TenSanPham AS productName,p.TenSanPham AS name,p.MaDanhMuc AS categoryId,p.PhanLoaiVTON AS vtonCategory,"
            + "(SELECT CONCAT('/api/v1/catalog/images/', h.MaHinhAnh, '/content?kind=original') FROM HinhAnhSanPham h"
            + " WHERE h.MaSanPham=p.MaSanPham"
            + " ORDER BY"
            + "   (COALESCE(h.DuongDanAnhGoc,'') NOT LIKE '%--ref%' AND h.MaMauSac=b.MaMauSac) DESC,"
            + "   (COALESCE(h.DuongDanAnhGoc,'') NOT LIKE '%--ref%' AND COALESCE(b.MaMauSac,'') <> ''"
            + "     AND SUBSTRING_INDEX(COALESCE(h.MaMauSac,''), ',', 1) = SUBSTRING_INDEX(COALESCE(b.MaMauSac,''), ',', 1)) DESC,"
            + "   (h.MaMauSac=b.MaMauSac) DESC,"
            + "   (COALESCE(h.DuongDanAnhGoc,'') NOT LIKE '%--ref%') DESC,"
            + "   h.LaAnhDaiDien DESC, h.ThuTuHienThi ASC, h.MaHinhAnh ASC LIMIT 1) AS productImageUrl "
            + "FROM BienTheSanPham b JOIN SanPham p ON p.MaSanPham=b.MaSanPham ";
    var exact = db.rows(selectSql + "WHERE b.MaQuanLyHangHoa=? OR b.MaBienThe=? LIMIT 1", clean, clean);
    if (!exact.isEmpty()) {
      var found = new LinkedHashMap<>(exact.getFirst());
      String pid = Db.text(found, "productId");
      found.put("variants", db.rows(selectSql + "WHERE b.MaSanPham=? ORDER BY b.SoLuongTonKho DESC, b.MaBienThe", pid));
      return found;
    }
    var byProduct = db.rows(selectSql + "WHERE b.MaSanPham=? OR UPPER(p.TenSanPham) LIKE ? ORDER BY b.SoLuongTonKho DESC, b.MaBienThe LIMIT 20", clean, "%" + clean.toUpperCase(Locale.ROOT) + "%");
    Problem.require(!byProduct.isEmpty(), 404, "NOT_FOUND", "Không tìm thấy mã sản phẩm hoặc SKU phù hợp.");
    var primary = new LinkedHashMap<>(byProduct.getFirst());
    primary.put("variants", byProduct);
    return primary;
  }

  /** Khách tại quầy tra bằng SĐT (lọc đang hoạt động, loại nhân sự nội bộ), trả kèm vai trò, tierPoints và birthdayEligible. */
  @GetMapping("/pos/customers")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> customer(@RequestParam String phone) {
    String raw = phone == null ? "" : phone.trim();
    String norm = AuthService.normalizeVnPhone(raw);
    var rows =
        db.rows(
            "SELECT u.MaNguoiDung AS userId,u.HoVaTen AS fullName,u.SoDienThoai AS phone,u.Email AS email,"
                + "u.NgaySinh AS birthday,u.DiemTichLuy AS points,u.HangThanhVien AS membership"
                + " FROM NguoiDung u WHERE (u.SoDienThoai=? OR u.SoDienThoai=?)"
                + " AND u.TrangThaiHoatDong='HOAT_DONG'"
                + " AND NOT EXISTS (SELECT 1 FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro"
                + "   WHERE nv.MaNguoiDung=u.MaNguoiDung"
                + "   AND (v.TenVaiTro='ROLE_SHOP_ADMIN' OR v.TenVaiTro LIKE 'ROLE_STAFF_%'))"
                + " LIMIT 1",
            raw,
            norm);
    Problem.require(!rows.isEmpty(), 404, "NOT_FOUND", "Không tìm thấy khách hàng với số điện thoại này.");
    return enrichPosCustomer(rows.getFirst());
  }

  /** Tạo nhanh tài khoản Khách vãng lai (VT006) ngay tại POS chỉ cần Họ tên + SĐT để tích/đổi điểm thưởng đồng bộ. */
  @PostMapping("/pos/customers/walk-in")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  @ResponseStatus(org.springframework.http.HttpStatus.CREATED)
  public Map<String, Object> createWalkInCustomer(
      @Valid @RequestBody WalkInCustomer b, Authentication a) {
    String fullName = b.fullName().trim().replaceAll("\\s+", " ");
    Problem.require(
        fullName.matches("^[\\p{L}\\s]+$"),
        422,
        "FULL_NAME_INVALID",
        "Họ và tên khách vãng lai không được chứa số hoặc ký tự đặc biệt.");
    String normPhone = AuthService.normalizeVnPhone(b.phone());
    Problem.require(
        normPhone.matches("0[0-9]{8,10}"),
        422,
        "PHONE_INVALID",
        "Số điện thoại Việt Nam không hợp lệ (9–11 chữ số, bắt đầu bằng 0 hoặc +84).");

    var existing =
        db.rows(
            "SELECT MaNguoiDung FROM NguoiDung WHERE SoDienThoai=? OR SoDienThoai=? FOR UPDATE",
            b.phone().trim(),
            normPhone);
    Problem.require(
        existing.isEmpty(),
        409,
        "PHONE_IN_USE",
        "Số điện thoại này đã có hồ sơ khách hàng trên hệ thống. Vui lòng tra cứu để gán vào hóa đơn.");

    String id = db.nextId("ND");
    String username = "vl_" + normPhone;
    if (db.count("SELECT COUNT(*) FROM NguoiDung WHERE TenDangNhap=?", username) > 0) {
      username = "vl_" + normPhone + "_" + UUID.randomUUID().toString().substring(0, 4);
    }
    byte[] randomSecret = new byte[32];
    new java.security.SecureRandom().nextBytes(randomSecret);
    String randomPass = Base64.getUrlEncoder().withoutPadding().encodeToString(randomSecret);

    db.exec(
        "INSERT INTO NguoiDung(MaNguoiDung,TenDangNhap,MatKhau,HoVaTen,SoDienThoai,Email,NgaySinh,GioiTinh)"
            + " VALUES(?,?,?,?,?,NULL,NULL,'KHAC')",
        id,
        username,
        passwords.encode(randomPass),
        fullName,
        normPhone);
    Problem.require(
        db.exec(
                "INSERT INTO NguoiDung_VaiTro(MaNguoiDung,MaVaiTro)"
                    + " SELECT ?,MaVaiTro FROM VaiTro WHERE TenVaiTro='ROLE_WALK_IN_CUSTOMER'",
                id)
            == 1,
        503,
        "ROLE_CONFIG_INVALID",
        "Hệ thống chưa thiết lập vai trò khách vãng lai VT006.");
    // Xóa ngay voucher chào mừng nếu trigger tự động chèn (khách vãng lai chỉ nhận khi đăng ký chính thức)
    db.exec("DELETE FROM NguoiDung_KhuyenMai WHERE MaNguoiDung=?", id);
    db.audit(a.getName(), "POS_WALK_IN_CREATE", id + ":" + normPhone);
    return enrichPosCustomer(
        Db.row(
            "userId", id,
            "fullName", fullName,
            "phone", normPhone,
            "email", null,
            "birthday", null,
            "points", 0,
            "membership", "DONG"));
  }

  private Map<String, Object> enrichPosCustomer(Map<String, Object> source) {
    var out = new LinkedHashMap<>(source);
    String uid = Db.text(out, "userId");
    List<String> roleNames =
        db.rows(
                "SELECT v.TenVaiTro FROM VaiTro v JOIN NguoiDung_VaiTro nv ON nv.MaVaiTro=v.MaVaiTro"
                    + " WHERE nv.MaNguoiDung=?",
                uid)
            .stream()
            .map(r -> Db.text(r, "TenVaiTro"))
            .toList();
    boolean isWalkIn = AuthService.isWalkInOnly(roleNames);
    int walletPoints = ((Number) out.getOrDefault("points", 0)).intValue();
    boolean birthdayEligible = false;
    if (!isWalkIn && out.get("birthday") != null) {
      try {
        String bStr = out.get("birthday").toString().trim();
        java.time.LocalDate dob =
            out.get("birthday") instanceof java.sql.Date sd
                ? sd.toLocalDate()
                : java.time.LocalDate.parse(bStr.length() > 10 ? bStr.substring(0, 10) : bStr);
        if (dob.getMonthValue() == java.time.LocalDate.now().getMonthValue()) {
          long usedThisYear =
              db.count(
                  "SELECT COUNT(*) FROM DonHang d JOIN KhuyenMai k ON k.MaKhuyenMai=d.MaKhuyenMai"
                      + " WHERE d.MaNguoiDung=? AND k.MaPhieuGiamGia='BIRTHDAY15'"
                      + " AND YEAR(d.NgayTao)=YEAR(CURRENT_DATE)"
                      + " AND d.TrangThaiDonHang NOT IN ('DA_HUY','TRA_HANG')",
                  uid);
          birthdayEligible = usedThisYear == 0;
        }
      } catch (Exception ignored) {}
    }
    out.put("roles", roleNames);
    out.put("isWalkIn", isWalkIn);
    out.put("tierPoints", OrderService.computeTierPoints(db, uid, walletPoints));
    out.put("birthdayEligible", birthdayEligible);
    return out;
  }

  /** Cảnh báo tồn thấp dùng chung POS/kho, phân trang có giới hạn. */
  @GetMapping("/staff/inventory/low-stock")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER','STAFF_WAREHOUSE')")
  public List<Map<String, Object>> lowStock(
      @RequestParam(defaultValue = "5") int threshold,
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "20") int size) {
    Problem.require(
        threshold >= 0 && threshold <= 1000, 422, "THRESHOLD_INVALID", "Ngưỡng 0..1000.");
    return db.rows(
        "SELECT b.MaBienThe AS variantId,b.MaSanPham AS productId,p.TenSanPham AS productName,"
            + "b.MaQuanLyHangHoa AS sku,b.KichCo AS size,b.TenMau AS colorName,b.MaMauSac AS colors,"
            + "b.GiaNiemYet AS price,b.GiaKhuyenMai AS salePrice,b.SoLuongTonKho AS stock,"
            + "b.ViTriGiaKe AS shelf,b.TrangThai AS status "
            + "FROM BienTheSanPham b JOIN SanPham p ON p.MaSanPham=b.MaSanPham "
            + "WHERE b.SoLuongTonKho<=? ORDER BY b.SoLuongTonKho,b.MaBienThe LIMIT ? OFFSET ?",
        threshold,
        size,
        Db.offset(page, size));
  }

  /** Nhập hàng/cân kho ghi dấu vết và chặn tồn âm. */
  @PostMapping("/staff/inventory/adjustments")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  @Transactional
  public Map<String, Object> adjust(
      @RequestHeader("Idempotency-Key") String key,
      @Valid @RequestBody Adjustment b,
      Authentication a) {
    String old = keys.existing(a.getName(), "INVENTORY_ADJUST", key, b);
    if (old != null) return Map.of("updated", true, "movementId", old);
    Problem.require(b.type() == null || b.delta() > 0, 422, "STOCK_RECEIPT_INVALID",
        "Số lượng nhập kho phải lớn hơn 0.");
    String movement =
        stock.moveWithId(b.variantId(), b.delta(), b.type() == null ? "KIEM_KE_CAN_KHO" : b.type(),
            null, a.getName(), b.reason(),keys.resourceId(a.getName(),"INVENTORY_ADJUST",key,"BDK"));
    keys.complete(a.getName(), "INVENTORY_ADJUST", key, movement);
    return Map.of("updated", true, "movementId", movement);
  }

  /** Sổ cái kho theo SKU. */
  @GetMapping("/staff/inventory/movements")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public List<Map<String, Object>> movements(
      @RequestParam String variantId,
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "20") int size) {
    return db.rows(
        "SELECT MaBienDong AS movementId,LoaiBienDong AS type,SoLuongThayDoi AS"
            + " delta,SoLuongTonTruoc AS beforeStock,SoLuongTonSau AS afterStock,MaThamChieu AS"
            + " referenceId,GhiChu AS reason,NgayThucHien AS createdAt FROM BienDongKho WHERE"
            + " MaBienThe=? ORDER BY NgayThucHien DESC,MaBienDong LIMIT ? OFFSET ?",
        variantId,
        size,
        Db.offset(page, size));
  }

  /** Chuẩn hóa tọa độ kệ từ CSDL sang đối tượng {day, ke, tang} cho UI kho điều phối. */
  public static Map<String, Object> parseShelf(String raw) {
    if (raw == null || raw.isBlank()) {
      return Map.of("day", "A", "ke", "KHO-01", "tang", 1);
    }
    String clean = raw.trim().toUpperCase(Locale.ROOT);
    String day = "A";
    int tang = 1;
    var m = java.util.regex.Pattern.compile("(?:KE-)?([A-Z])[-_]?(\\d+)?").matcher(clean);
    if (m.find()) {
      if (m.group(1) != null) day = m.group(1);
      if (m.group(2) != null) {
        try {
          tang = (Integer.parseInt(m.group(2)) % 4) + 1;
        } catch (Exception ignored) {}
      }
    }
    return Map.of("day", day, "ke", clean, "tang", tang);
  }

  /** Đơn staff: shipper thấy đơn được phân hoặc nhận thêm, kho thấy toàn bộ đơn kèm chi tiết dòng hàng & kệ. */
  @GetMapping("/staff/orders")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE','STAFF_CASHIER','STAFF_SHIPPER')")
  public List<Map<String, Object>> staffOrders(
      Authentication a,
      @RequestParam(required = false) String status,
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "100") int size) {
    String where;
    List<Object> params = new ArrayList<>();
    if (has(a, "SHOP_ADMIN") || has(a, "STAFF_WAREHOUSE")) {
      if (status != null && !status.isBlank()) {
        where = " WHERE TrangThaiDonHang=?";
        params.add(status);
      } else {
        where = " WHERE 1=1";
      }
    } else if (has(a, "STAFF_CASHIER")) {
      where = " WHERE MaThuNgan=?";
      params.add(a.getName());
    } else {
      where = " WHERE MaNguoiGiaoHang=?";
      params.add(a.getName());
    }

    params.add(size);
    params.add(Db.offset(page, size));

    var list = db.rows(
        OrderService.SUMMARY + where + " ORDER BY NgayTao DESC LIMIT ? OFFSET ?",
        params.toArray());

    Map<String, String> orderSettlementStatus = mapOrderSettlementStatuses();
    for (var r : list) {
      String id = Db.text(r, "orderId");
      orders.enrichDeliveryMeta(r);
      r.put("id", id);
      r.put("receiver", r.get("recipientName"));
      r.put("phone", r.get("phone"));
      r.put("address", r.get("address"));
      r.put("placedAt", r.get("createdAt") != null ? r.get("createdAt").toString() : "");
      r.put(
          "total",
          Db.money(r, "subtotal")
              .subtract(Db.money(r, "discount"))
              .add(Db.money(r, "shippingFee"))
              .max(BigDecimal.ZERO));

      String pm = Db.text(r, "paymentMethod");
      r.put("payment", pm.contains("VIETQR") ? "VIETQR" : "COD");
      r.put("cod", r.get("collectAmount") != null ? ((Number) r.get("collectAmount")).doubleValue() : 0.0);
      if (orderSettlementStatus.containsKey(id)) {
        r.put("settlementStatus", orderSettlementStatus.get(id));
      }

      String shipperId = (String) r.get("shipperId");
      String carrierName = Db.text(r, "carrierName");
      if (shipperId != null && !shipperId.isBlank()) {
        var sh = db.one("SELECT HoVaTen FROM NguoiDung WHERE MaNguoiDung=?", shipperId);
        String name = Db.text(sh, "HoVaTen");
        r.put("shipper", name.isBlank() ? "Shipper " + shipperId : name);
        r.put("shipperName", name.isBlank() ? "Shipper " + shipperId : name);
      } else if (!carrierName.isBlank()) {
        String extCode = Db.text(r, "externalTrackingCode");
        String display = extCode.isBlank() ? carrierName : carrierName + " (" + extCode + ")";
        r.put("shipper", display);
        r.put("shipperName", display);
      } else {
        r.put("shipper", "Chưa phân công");
        r.put("shipperName", "Chưa phân công");
      }

      var lines = db.rows(
          "SELECT c.MaChiTietDonHang AS lineId, c.MaBienThe AS variantId, "
              + "b.MaQuanLyHangHoa AS sku, b.MaQuanLyHangHoa AS barcode, "
              + "c.TenSanPhamLucDatHang AS ten, c.TenSanPhamLucDatHang AS name, "
              + "c.KichCoLucDatHang AS size, c.TenMauLucDatHang AS mau, c.TenMauLucDatHang AS colorName, "
              + "c.SoLuong AS qty, c.SoLuong AS quantity, c.DonGiaLucDatHang AS unitPrice, "
              + "b.ViTriGiaKe AS shelf "
              + "FROM ChiTietDonHang c "
              + "JOIN BienTheSanPham b ON b.MaBienThe = c.MaBienThe "
              + "WHERE c.MaDonHang=? ORDER BY b.ViTriGiaKe, b.MaQuanLyHangHoa",
          id);

      for (var l : lines) {
        String shelfStr = (String) l.get("shelf");
        l.put("shelf", parseShelf(shelfStr));
      }

      r.put("lines", lines);
      r.put("items", lines);
    }
    return list;
  }

  /** Danh sách nhân viên giao hàng đang hoạt động kèm KhuVucPhuTrach thực tế & số đơn đang giao để kho gợi ý thông minh. */
  @GetMapping("/staff/shippers")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public List<Map<String, Object>> shippers() {
    return db.rows(
        "SELECT u.MaNguoiDung AS id, u.HoVaTen AS name, u.SoDienThoai AS phone, "
            + "COALESCE(u.KhuVucPhuTrach, '') AS serviceAreas, "
            + "CASE WHEN COALESCE(u.KhuVucPhuTrach, '') <> '' THEN CONCAT('Tuyến ', u.KhuVucPhuTrach) ELSE 'Chưa phân tuyến cố định' END AS route, "
            + "(SELECT COUNT(*) FROM DonHang d WHERE d.MaNguoiGiaoHang = u.MaNguoiDung AND d.TrangThaiDonHang = 'DANG_GIAO_HANG') AS activeOrdersCount "
            + "FROM NguoiDung u "
            + "JOIN NguoiDung_VaiTro nv ON nv.MaNguoiDung = u.MaNguoiDung "
            + "JOIN VaiTro v ON v.MaVaiTro = nv.MaVaiTro "
            + "WHERE v.TenVaiTro = 'ROLE_STAFF_SHIPPER' AND u.TrangThaiHoatDong = 'HOAT_DONG' "
            + "ORDER BY activeOrdersCount ASC, u.MaNguoiDung");
  }

  /** Tra cứu đơn HOAN_TAT toàn cửa hàng (cả ONLINE_APP O2O lẫn TAI_QUAY_POS mọi ca) phục vụ nhận đổi trả tại quầy. */
  @GetMapping("/staff/orders/return-lookup")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER','STAFF_WAREHOUSE')")
  public List<Map<String, Object>> returnLookup(@RequestParam(defaultValue = "") String q) {
    String clean = q == null ? "" : q.trim();
    Problem.require(clean.length() >= 2 && clean.length() <= 60, 400, "QUERY_INVALID", "Nhập tối thiểu 2 ký tự (Mã đơn, SĐT hoặc Tên khách).");
    String like = "%" + clean + "%";
    var rows =
        db.rows(
            OrderService.SUMMARY
                + " WHERE TrangThaiDonHang='HOAN_TAT'"
                + " AND (MaDonHang LIKE ? OR SoDienThoaiNhan LIKE ? OR TenNguoiNhan LIKE ?)"
                + " ORDER BY NgayTao DESC LIMIT 25",
            like,
            like,
            like);
    for (var r : rows) {
      String oid = Db.text(r, "orderId");
      orders.enrichDeliveryMeta(r);
      var full = db.rows("SELECT ThoiGianThanhToan, NgayCapNhat, NgayTao FROM DonHang WHERE MaDonHang=?", oid);
      long days = full.isEmpty() ? 0L : OrderService.daysSinceCompleted(full.getFirst());
      r.put("id", oid);
      r.put("daysSinceCompleted", days);
      r.put("withinReturnWindow", days <= OrderService.RETURN_WINDOW_DAYS);
      r.put("returnWindowDays", OrderService.RETURN_WINDOW_DAYS);
      BigDecimal sub = Db.money(r, "subtotal");
      BigDecimal disc = Db.money(r, "discount");
      BigDecimal ship = Db.money(r, "shippingFee");
      r.put("total", sub.subtract(disc).add(ship).max(BigDecimal.ZERO));
      var lines =
          db.rows(
              "SELECT c.MaBienThe AS variantId, b.MaQuanLyHangHoa AS sku, c.TenSanPhamLucDatHang AS productName,"
                  + " c.KichCoLucDatHang AS size, c.TenMauLucDatHang AS colorName, c.SoLuong AS quantity, c.DonGiaLucDatHang AS unitPrice"
                  + " FROM ChiTietDonHang c JOIN BienTheSanPham b ON b.MaBienThe=c.MaBienThe WHERE c.MaDonHang=?",
              oid);
      r.put("items", lines);
    }
    return rows;
  }

  /** Chi tiết để in pick list/receipt; staff không được lấy đơn ngoài phạm vi. Cho phép tìm theo mã đơn hoặc mã SKU/Barcode. */
  @GetMapping("/staff/orders/{id}")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE','STAFF_CASHIER','STAFF_SHIPPER')")
  public Map<String, Object> staffOrder(Authentication a, @PathVariable String id) {
    String clean = id.trim().toUpperCase().replaceFirst("^#", "").replaceFirst("^YFS(?!-)", "");
    String target = clean;
    if (clean.matches("^\\d+$")) {
      target = String.format("DH%08d", Long.parseLong(clean));
    }

    var check = db.rows("SELECT MaDonHang FROM DonHang WHERE MaDonHang=?", target);
    if (check.isEmpty()) {
      var byEnd = db.rows("SELECT MaDonHang FROM DonHang WHERE MaDonHang LIKE ? ORDER BY NgayTao DESC LIMIT 1", "%" + clean);
      if (!byEnd.isEmpty()) {
        target = Db.text(byEnd.get(0), "MaDonHang");
      } else {
        var bySku = db.rows(
            "SELECT d.MaDonHang FROM DonHang d "
                + "JOIN ChiTietDonHang c ON c.MaDonHang = d.MaDonHang "
                + "JOIN BienTheSanPham b ON b.MaBienThe = c.MaBienThe "
                + "WHERE UPPER(b.MaQuanLyHangHoa) = ? "
                + "ORDER BY CASE WHEN d.TrangThaiDonHang IN ('TRA_HANG', 'DANG_GIAO_HANG') THEN 1 ELSE 2 END, d.NgayTao DESC LIMIT 1",
            clean);
        if (!bySku.isEmpty()) {
          target = Db.text(bySku.get(0), "MaDonHang");
        }
      }
    }

    var o = orders.detail(target);
    Problem.require(
        has(a, "SHOP_ADMIN")
            || has(a, "STAFF_WAREHOUSE")
            || a.getName().equals(o.get("shipperId"))
            || (has(a, "STAFF_CASHIER") && Set.of("HOAN_TAT", "TRA_HANG").contains(String.valueOf(o.get("status"))))
            || db.count(
                    "SELECT COUNT(*) FROM DonHang WHERE MaDonHang=? AND MaThuNgan=?",
                    target,
                    a.getName())
                > 0,
        404,
        "NOT_FOUND",
        "Không có đơn trong phạm vi của bạn.");

    o.put("id", target);
    o.put("receiver", o.get("recipientName"));
    o.put("phone", o.get("phone"));
    o.put("address", o.get("address"));
    var settleRows =
        db.rows(
            "SELECT q.TrangThai AS status FROM DonHang d JOIN QuyetToanCOD q ON q.MaQuyetToan=d.MaQuyetToan"
                + " WHERE d.MaDonHang=? AND q.TrangThai IN ('CHO_THU_NGAN_XAC_NHAN','DA_QUYET_TOAN')",
            target);
    if (!settleRows.isEmpty()) {
      o.put("settlementStatus", Db.text(settleRows.getFirst(), "status"));
    }

    var lines = db.rows(
        "SELECT c.MaChiTietDonHang AS lineId, c.MaBienThe AS variantId, "
            + "b.MaQuanLyHangHoa AS sku, b.MaQuanLyHangHoa AS barcode, "
            + "c.TenSanPhamLucDatHang AS ten, c.TenSanPhamLucDatHang AS name, "
            + "c.KichCoLucDatHang AS size, c.TenMauLucDatHang AS mau, c.TenMauLucDatHang AS colorName, "
            + "c.SoLuong AS qty, c.SoLuong AS quantity, c.DonGiaLucDatHang AS unitPrice, "
            + "b.ViTriGiaKe AS shelf "
            + "FROM ChiTietDonHang c "
            + "JOIN BienTheSanPham b ON b.MaBienThe = c.MaBienThe "
            + "WHERE c.MaDonHang=? ORDER BY b.ViTriGiaKe, b.MaQuanLyHangHoa",
        target);

    for (var l : lines) {
      l.put("shelf", parseShelf((String) l.get("shelf")));
    }
    o.put("lines", lines);
    return o;
  }

  /** Kho nhận đơn và chuyển sang đóng gói. */
  @PostMapping("/staff/orders/{id}/pack")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public Map<String, Object> pack(@PathVariable String id, Authentication a) {
    return orders.transition(id, a.getName(), "pack", null);
  }

  /** Kho phân công Shipper nội bộ HOẶC bàn giao Đối tác vận chuyển 3PL / Đội xe gom hàng. */
  @PostMapping("/staff/orders/{id}/assign")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public Map<String, Object> assign(
      @PathVariable String id, @Valid @RequestBody Assignment b, Authentication a) {
    if (b.carrierId() != null && !b.carrierId().isBlank()) {
      return orders.assignCarrier(id, a.getName(), b.carrierId().trim(), b.externalTrackingCode());
    }
    Problem.require(
        b.shipperId() != null && !b.shipperId().isBlank(),
        422,
        "ASSIGNEE_REQUIRED",
        "Vui lòng chọn Shipper nội bộ hoặc Đơn vị vận chuyển đối tác.");
    return orders.transition(id, a.getName(), "assign", b.shipperId().trim());
  }

  /** Kho thu hồi kiện bàn giao nhầm về lại trạng thái Đang đóng gói (trước khi shipper giao xong). */
  @PostMapping("/staff/orders/{id}/unassign")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public Map<String, Object> unassign(@PathVariable String id, Authentication a) {
    return orders.transition(id, a.getName(), "unassign", null);
  }

  /** Shipper xác nhận đã giao hàng (hoặc Kho/Admin chốt hoàn tất cho đơn bàn giao 3PL). */
  @PostMapping(
      value = "/staff/orders/{id}/deliver",
      consumes = org.springframework.http.MediaType.APPLICATION_JSON_VALUE)
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER','STAFF_WAREHOUSE')")
  public Map<String, Object> deliver(
      @PathVariable String id,
      @RequestBody(required = false) Map<String, Object> body,
      Authentication a) {
    String podKey = null;
    String collectedMethod = body == null ? null : Objects.toString(body.get("collectedMethod"), null);
    String transferRef = body == null ? null : Objects.toString(body.get("transferRef"), null);
    if (body != null && body.get("podPhoto") instanceof String raw && !raw.isBlank() && media != null) {
      int comma = raw.indexOf(',');
      String b64 = comma >= 0 ? raw.substring(comma + 1).trim() : raw.trim();
      byte[] decoded;
      try {
        decoded = Base64.getDecoder().decode(b64);
      } catch (IllegalArgumentException e) {
        throw new Problem(415, "IMAGE_INVALID", "Dữ liệu ảnh bằng chứng giao hàng không hợp lệ.");
      }
      podKey = media.savePodImage(id, decoded);
    }
    try {
      return orders.deliverOrder(id, a.getName(), podKey, collectedMethod, transferRef);
    } catch (RuntimeException ex) {
      if (podKey != null && media != null) media.deletePodImage(podKey);
      throw ex;
    }
  }

  /** Shipper xác nhận đã giao kèm tải file ảnh bằng chứng giao hàng (POD) trực tiếp lên R2 private bucket. */
  @PostMapping(
      value = "/staff/orders/{id}/deliver",
      consumes = org.springframework.http.MediaType.MULTIPART_FORM_DATA_VALUE)
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER')")
  public Map<String, Object> deliverMultipart(
      @PathVariable String id,
      @RequestParam(value = "file", required = false) org.springframework.web.multipart.MultipartFile file,
      @RequestParam(value = "collectedMethod", required = false) String collectedMethod,
      @RequestParam(value = "transferRef", required = false) String transferRef,
      Authentication a)
      throws java.io.IOException {
    Problem.require(file != null && !file.isEmpty(), 422, "POD_REQUIRED", "Vui lòng chụp hoặc tải ảnh bằng chứng giao hàng (POD).");
    Problem.require(media != null, 503, "STORAGE_UNAVAILABLE", "Dịch vụ lưu trữ ảnh chưa sẵn sàng.");
    String podKey = media.savePodImage(id, file.getBytes());
    try {
      return orders.deliverOrder(id, a.getName(), podKey, collectedMethod, transferRef);
    } catch (RuntimeException ex) {
      media.deletePodImage(podKey);
      throw ex;
    }
  }

  /** Đọc ảnh bằng chứng giao hàng (POD) từ R2 private: chỉ mở cho Chủ đơn (Customer), Shipper giao đơn đó và Admin. */
  @GetMapping(value = "/orders/{id}/pod-photo", produces = org.springframework.http.MediaType.IMAGE_PNG_VALUE)
  public org.springframework.http.ResponseEntity<byte[]> podPhoto(
      @PathVariable String id, Authentication a) {
    Problem.require(a != null && media != null, 404, "NOT_FOUND", "Không tìm thấy ảnh bằng chứng giao hàng.");
    var rows =
        db.rows(
            "SELECT MaNguoiDung, MaNguoiGiaoHang, AnhBangChungGiaoHang FROM DonHang WHERE MaDonHang=?",
            id);
    Problem.require(!rows.isEmpty(), 404, "NOT_FOUND", "Không tìm thấy đơn hàng.");
    var o = rows.getFirst();
    String podKey = Db.text(o, "AnhBangChungGiaoHang");
    boolean isAdmin = has(a, "SHOP_ADMIN");
    boolean isAssignedShipper =
        has(a, "STAFF_SHIPPER") && a.getName().equals(Db.text(o, "MaNguoiGiaoHang"));
    boolean isOrderCustomer =
        has(a, "CUSTOMER") && a.getName().equals(Db.text(o, "MaNguoiDung"));
    if (!isAdmin && !isAssignedShipper && !isOrderCustomer) {
      throw new Problem(404, "NOT_FOUND", "Không tìm thấy ảnh bằng chứng giao hàng.");
    }
    Problem.require(!podKey.isBlank(), 404, "NOT_FOUND", "Đơn hàng này chưa có ảnh bằng chứng giao hàng.");
    byte[] bytes = media.readPodImage(podKey);
    return org.springframework.http.ResponseEntity.ok()
        .contentType(org.springframework.http.MediaType.IMAGE_PNG)
        .header("Cache-Control", "private, no-store")
        .body(bytes);
  }

  /** Shipper gửi báo cáo khẩn khi lỡ bấm nhầm Hoàn tất để Chủ shop kiểm tra và mở lại. */
  @PostMapping("/staff/orders/{id}/report-mistake")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER')")
  public Map<String, Object> reportMistake(
      @PathVariable String id,
      @RequestBody(required = false) MistakeReport body,
      Authentication a) {
    var o = db.one("SELECT MaDonHang, MaNguoiGiaoHang, TrangThaiDonHang FROM DonHang WHERE MaDonHang=?", id);
    Problem.require("HOAN_TAT".equals(o.get("TrangThaiDonHang")), 409, "ORDER_STATE_INVALID", "Đơn không ở trạng thái Hoàn tất.");
    Problem.require(has(a, "SHOP_ADMIN") || a.getName().equals(o.get("MaNguoiGiaoHang")),
        403, "FORBIDDEN", "Bạn không phải người giao đơn này.");
    String reason = (body != null && body.reason() != null && !body.reason().isBlank())
        ? body.reason().trim()
        : "Shipper báo bấm nhầm trạng thái Hoàn tất";
    notifications.notifyAdmins(
        "Yêu cầu mở lại đơn #" + id + " (báo nhầm Hoàn tất)",
        "Shipper " + a.getName() + " báo lỡ bấm nhầm Hoàn tất đơn #" + id + ": " + reason,
        "DON_HANG",
        "/admin/dashboard?tab=operations&order=" + id);
    db.audit(a.getName(), "SHIPPER_REPORT_MISTAKE", id);
    return Map.of("reported", true, "orderId", id);
  }

  /** Chủ shop mở lại đơn giao nhầm về Đang giao hàng và xóa ảnh POD nhầm. */
  @PostMapping("/admin/orders/{id}/reopen-delivery")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> reopenDelivery(
      @PathVariable String id,
      @RequestBody(required = false) MistakeReport body,
      Authentication a) {
    var old = db.one("SELECT AnhBangChungGiaoHang FROM DonHang WHERE MaDonHang=?", id);
    String oldPod = Db.text(old, "AnhBangChungGiaoHang");
    var updated = orders.reopenDeliveredOrder(id, a.getName(), body == null ? null : body.reason());
    if (!oldPod.isBlank() && media != null) {
      media.deletePodImage(oldPod);
    }
    return updated;
  }

  /** Chủ shop xác nhận đã hoàn tiền cho khách đối với đơn hủy hoặc trả hàng đã thanh toán. */
  @PostMapping("/admin/orders/{id}/refund")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> refundOrder(
      @PathVariable String id,
      @RequestBody(required = false) RefundConfirmation body,
      Authentication a) {
    return orders.markRefunded(
        id,
        a.getName(),
        body == null ? null : body.transactionRef(),
        body == null ? null : body.note());
  }

  /** Giao thất bại chuyển về kho chờ phân lại hoặc cập nhật số lần giao và lý do (hỗ trợ cả Kho/Admin cập nhật đơn 3PL). */
  @PostMapping("/staff/orders/{id}/delivery-failed")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER','STAFF_WAREHOUSE')")
  public Map<String, Object> failed(
      @PathVariable String id,
      @RequestBody(required = false) Map<String, String> body,
      Authentication a) {
    String reason = body != null ? body.getOrDefault("reason", "KHONG_NGHE_MAY") : "KHONG_NGHE_MAY";
    String note = body != null ? body.getOrDefault("note", "") : "";
    return orders.deliveryFailed(id, a.getName(), reason, note);
  }

  /** Kiện hàng đã đóng gói đang chờ bàn giao cho shipper tiếp nhận thêm (đầy đủ cả chuẩn orderId lẫn alias maDon). */
  @GetMapping("/staff/shipper/pending-parcels")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER')")
  public List<Map<String, Object>> pendingParcels() {
    return db.rows(
        "SELECT MaDonHang AS orderId, MaDonHang AS id, MaDonHang AS maDon, "
            + "TenNguoiNhan AS recipientName, TenNguoiNhan AS khach, "
            + "SoDienThoaiNhan AS phone, SoDienThoaiNhan AS sdt, "
            + "DiaChiGiaoChiTiet AS address, DiaChiGiaoChiTiet AS diaChi, "
            + "SoTienThuHo AS collectAmount, SoTienThuHo AS soTienThuHo, "
            + "PhuongThucThanhToan AS paymentMethod, "
            + "COALESCE(GhiChuDonHang, 'Cho xem hàng, không cho thử') AS orderNote, "
            + "COALESCE(GhiChuDonHang, 'Cho xem hàng, không cho thử') AS ghiChu, "
            + "SoLanGiao AS deliveryAttempts, SoLanGiao AS soLanGiao, 'DANG_DONG_GOI' AS status "
            + "FROM DonHang "
            + "WHERE KenhBanHang='ONLINE_APP' AND TrangThaiDonHang='DANG_DONG_GOI' AND MaNguoiGiaoHang IS NULL AND MaDonViVanChuyen IS NULL "
            + "ORDER BY NgayTao DESC LIMIT 50");
  }

  /** Shipper quét nhận thêm kiện hàng đóng gói vào lộ trình giao cá nhân. */
  @PostMapping("/staff/orders/{id}/pickup")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER')")
  public Map<String, Object> pickup(@PathVariable String id, Authentication a) {
    String clean = id.trim().toUpperCase(Locale.ROOT)
        .replaceFirst("^HTTPS?://[^/]+/TRACK/", "")
        .replaceFirst("^#", "")
        .replaceFirst("^YFS(?!-)", "");
    return orders.transition(clean, a.getName(), "pickup", a.getName());
  }

  /** Tổng hợp dữ liệu quyết toán ca thực tế của Shipper: tách bạch tiền COD nộp Thu ngân và kiện hoàn trả Kho. */
  @GetMapping("/staff/shipper/settlement")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER')")
  public Map<String, Object> shipperSettlement(
      Authentication a, @RequestParam(required = false) String shipperId) {
    String targetShipper = (has(a, "SHOP_ADMIN") && shipperId != null && !shipperId.isBlank())
        ? shipperId.trim()
        : a.getName();
    return buildShipperSettlementSummary(targetShipper);
  }

  /** Quyết toán ca giao hàng cuối ngày của shipper tạo phiếu nộp COD bền vững trong QuyetToanCOD (ACID + FOR UPDATE). */
  @PostMapping("/staff/shipper/settle")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_SHIPPER')")
  public Map<String, Object> settle(
      Authentication a, @RequestBody(required = false) SettleRequest body) {
    var unsettledRows =
        db.rows(
            "SELECT MaDonHang AS orderId, SoTienThuHo AS collectAmount"
                + " FROM DonHang"
                + " WHERE MaNguoiGiaoHang=? AND KenhBanHang='ONLINE_APP'"
                + " AND TrangThaiDonHang='HOAN_TAT' AND PhuongThucThanhToan='COD_TIEN_MAT_KHI_NHAN'"
                + " AND SoTienThuHo > 0 AND MaQuyetToan IS NULL"
                + " ORDER BY NgayCapNhat DESC FOR UPDATE",
            a.getName());
    if (unsettledRows.isEmpty()) {
      if (body == null) {
        db.audit(a.getName(), "SHIPPER_SETTLE", a.getName());
        return Map.of("settled", true, "amount", BigDecimal.ZERO, "timestamp", java.time.Instant.now().toString());
      }
      throw new Problem(409, "NO_UNSETTLED_COD", "Không còn đơn tiền mặt COD nào chờ bàn giao quyết toán.");
    }

    Map<String, BigDecimal> eligibleMap = new LinkedHashMap<>();
    for (var row : unsettledRows) {
      eligibleMap.put(Db.text(row, "orderId"), Db.money(row, "collectAmount"));
    }

    List<String> selectedIds = new ArrayList<>();
    BigDecimal totalAmount = BigDecimal.ZERO;
    if (body != null && body.orderIds() != null && !body.orderIds().isEmpty()) {
      Set<String> requested = new LinkedHashSet<>(body.orderIds());
      for (String reqId : requested) {
        BigDecimal amt = eligibleMap.get(reqId);
        Problem.require(
            amt != null,
            409,
            "NO_UNSETTLED_COD",
            "Đơn hàng " + reqId + " không hợp lệ, không thuộc bạn hoặc đã nằm trong phiếu quyết toán khác.");
        selectedIds.add(reqId);
        totalAmount = totalAmount.add(amt);
      }
    } else {
      for (var entry : eligibleMap.entrySet()) {
        selectedIds.add(entry.getKey());
        totalAmount = totalAmount.add(entry.getValue());
      }
    }
    Problem.require(!selectedIds.isEmpty() && totalAmount.compareTo(BigDecimal.ZERO) > 0,
        409, "NO_UNSETTLED_COD", "Danh sách đơn chọn quyết toán không hợp lệ hoặc đã được nộp trước đó.");

    String rawMethod = (body == null || body.method() == null) ? "TIEN_MAT" : body.method().trim().toUpperCase(Locale.ROOT);
    String method = ("CHUYEN_KHOAN".equals(rawMethod) || "BANK_TRANSFER".equals(rawMethod))
        ? "CHUYEN_KHOAN"
        : "TIEN_MAT";
    String transferRef = (body == null || body.transferRef() == null) ? "" : body.transferRef().trim();
    String note = (body == null || body.note() == null) ? "" : body.note().trim();

    var shipperRow = db.one("SELECT HoVaTen, SoDienThoai FROM NguoiDung WHERE MaNguoiDung=?", a.getName());
    String shipperName = Db.text(shipperRow, "HoVaTen");
    if (shipperName.isBlank()) shipperName = a.getName();

    String settlementId = db.nextId("QT");
    String createdAt = java.time.Instant.now().toString();
    db.exec(
        "INSERT INTO QuyetToanCOD(MaQuyetToan,MaNhanVienGiaoVan,TongTienNop,DanhSachDonHang,"
            + "PhuongThucNop,MaGiaoDichChuyenKhoan,GhiChu,TrangThai)"
            + " VALUES(?,?,?,?,?,?,?,'CHO_THU_NGAN_XAC_NHAN')",
        settlementId,
        a.getName(),
        totalAmount,
        json.writeValueAsString(selectedIds),
        method,
        transferRef.isBlank() ? null : transferRef,
        note.isBlank() ? null : note);

    String placeholders = String.join(",", Collections.nCopies(selectedIds.size(), "?"));
    List<Object> updateArgs = new ArrayList<>();
    updateArgs.add(settlementId);
    updateArgs.addAll(selectedIds);
    int linked = db.exec(
        "UPDATE DonHang SET MaQuyetToan=? WHERE MaDonHang IN (" + placeholders + ") AND MaQuyetToan IS NULL",
        updateArgs.toArray());
    Problem.require(
        linked == selectedIds.size(),
        409,
        "SETTLEMENT_CONFLICT",
        "Một số đơn COD vừa được cập nhật đồng thời. Vui lòng tải lại và thử lại.");
    db.audit(a.getName(), "SHIPPER_SETTLE_CREATE", settlementId);

    String methodVi = VietnameseLabels.label(method);
    notifications.notifyRole(
        "ROLE_STAFF_CASHIER",
        "Phiếu nộp COD #" + settlementId + " chờ thu (" + totalAmount.setScale(0, java.math.RoundingMode.HALF_UP) + "đ)",
        "Shipper " + shipperName + " vừa gửi phiếu bàn giao " + selectedIds.size() + " đơn COD (" + methodVi + "). Vui lòng kiểm đếm & xác nhận trên POS.",
        "DON_HANG",
        "/pos/terminal?panel=cod");
    notifications.notifyAdmins(
        "Phiếu quyết toán COD #" + settlementId + " (" + methodVi + ")",
        "Shipper " + shipperName + " lập phiếu nộp COD #" + settlementId + ": " + totalAmount.setScale(0, java.math.RoundingMode.HALF_UP) + "đ (" + selectedIds.size() + " đơn).",
        "DON_HANG",
        "/admin/dashboard?tab=governance&view=shift");

    var saved = db.one(SETTLEMENT_SELECT + " WHERE q.MaQuyetToan=?", settlementId);
    var out = new LinkedHashMap<>(decorateSettlement(saved));
    out.put("settled", true);
    out.put("timestamp", createdAt);
    return out;
  }

  /** Danh sách phiếu bàn giao COD của Shipper để Thu ngân POS hoặc Chủ shop kiểm đếm và xác nhận. */
  @GetMapping("/pos/cod-settlements")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public List<Map<String, Object>> listCodSettlements(
      @RequestParam(required = false) String status) {
    List<Map<String, Object>> rows =
        (status == null || status.isBlank())
            ? db.rows(SETTLEMENT_SELECT + " ORDER BY q.ThoiGianTao DESC, q.MaQuyetToan DESC")
            : db.rows(
                SETTLEMENT_SELECT + " WHERE q.TrangThai=? ORDER BY q.ThoiGianTao DESC, q.MaQuyetToan DESC",
                status.trim().toUpperCase(Locale.ROOT));
    return rows.stream().map(this::decorateSettlement).toList();
  }

  /** Thu ngân hoặc Chủ shop xác nhận đã nhận đủ tiền COD từ Shipper (nếu Tiền mặt tự gắn vào ca POS đang mở). */
  @PostMapping("/pos/cod-settlements/{id}/confirm")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> confirmCodSettlement(
      @PathVariable String id,
      @RequestBody(required = false) SettlementDecision body,
      Authentication a) {
    var row = db.one(SETTLEMENT_SELECT + " WHERE q.MaQuyetToan=? FOR UPDATE", id);
    Problem.require(
        "CHO_THU_NGAN_XAC_NHAN".equals(Db.text(row, "status")),
        409,
        "SETTLEMENT_STATE_INVALID",
        "Phiếu quyết toán này đã được xử lý trước đó.");
    String rawMethod = (body != null && body.method() != null && !body.method().isBlank())
        ? body.method().trim().toUpperCase(Locale.ROOT)
        : Db.text(row, "method");
    String finalMethod = ("CHUYEN_KHOAN".equals(rawMethod) || "BANK_TRANSFER".equals(rawMethod))
        ? "CHUYEN_KHOAN"
        : "TIEN_MAT";
    String shiftId = null;
    if ("TIEN_MAT".equals(finalMethod)) {
      var openShifts = db.rows(
          "SELECT MaCaLamViec FROM CaLamViecThuNgan WHERE MaThuNgan=? AND TrangThaiCa='DANG_MO'"
              + " ORDER BY ThoiGianMoCa DESC LIMIT 1 FOR UPDATE",
          a.getName());
      if (openShifts.isEmpty() && !has(a, "SHOP_ADMIN")) {
        throw new Problem(409, "SHIFT_REQUIRED", "Thu ngân cần mở ca làm việc trước khi nhận tiền mặt COD bỏ vào két POS.");
      }
      if (!openShifts.isEmpty()) {
        shiftId = Db.text(openShifts.getFirst(), "MaCaLamViec");
      }
    }
    String transferRef = (body != null && body.transferRef() != null && !body.transferRef().isBlank())
        ? body.transferRef().trim()
        : Db.text(row, "transferRef");
    String confirmNote = (body != null && body.note() != null && !body.note().isBlank())
        ? body.note().trim()
        : Db.text(row, "note");

    db.exec(
        "UPDATE QuyetToanCOD SET TrangThai='DA_QUYET_TOAN', PhuongThucNop=?, MaGiaoDichChuyenKhoan=?,"
            + " GhiChu=?, MaCaLamViec=?, MaNguoiXuLy=?, ThoiGianXuLy=CURRENT_TIMESTAMP"
            + " WHERE MaQuyetToan=?",
        finalMethod,
        transferRef.isBlank() ? null : transferRef,
        confirmNote.isBlank() ? null : confirmNote,
        shiftId,
        a.getName(),
        id);
    db.audit(a.getName(), "COD_SETTLEMENT_CONFIRM", id);

    String shipperId = Db.text(row, "shipperId");
    if (!shipperId.isBlank()) {
      notifications.notifyUser(
          shipperId,
          "Đã xác nhận quyết toán COD #" + id,
          "Thu ngân/Chủ shop đã xác nhận nhận đủ " + Db.money(row, "amount").setScale(0, java.math.RoundingMode.HALF_UP) + "đ (" + VietnameseLabels.label(finalMethod) + ") cho phiếu #" + id + ".",
          "DON_HANG",
          "/shipper/deliveries");
    }
    return decorateSettlement(db.one(SETTLEMENT_SELECT + " WHERE q.MaQuyetToan=?", id));
  }

  /** Từ chối phiếu bàn giao COD khi số tiền mặt thực đếm hoặc bill chuyển khoản chưa khớp; mở khóa DonHang.MaQuyetToan nhưng giữ lịch sử JSON. */
  @PostMapping("/pos/cod-settlements/{id}/reject")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> rejectCodSettlement(
      @PathVariable String id,
      @RequestBody(required = false) SettlementDecision body,
      Authentication a) {
    var row = db.one(SETTLEMENT_SELECT + " WHERE q.MaQuyetToan=? FOR UPDATE", id);
    Problem.require(
        "CHO_THU_NGAN_XAC_NHAN".equals(Db.text(row, "status")),
        409,
        "SETTLEMENT_STATE_INVALID",
        "Phiếu quyết toán không còn ở trạng thái chờ xác nhận.");
    String reason = (body != null && body.note() != null && !body.note().isBlank())
        ? body.note().trim()
        : "Số tiền hoặc chứng từ chuyển khoản chưa khớp thực tế";
    db.exec(
        "UPDATE QuyetToanCOD SET TrangThai='TU_CHOI', MaNguoiXuLy=?, LyDoTuChoi=?,"
            + " ThoiGianXuLy=CURRENT_TIMESTAMP WHERE MaQuyetToan=?",
        a.getName(),
        reason,
        id);
    // Mở khóa các đơn hàng để Shipper lập phiếu nộp lại; DanhSachDonHang JSON trên QuyetToanCOD vẫn giữ nguyên làm dấu vết kiểm toán.
    db.exec("UPDATE DonHang SET MaQuyetToan=NULL WHERE MaQuyetToan=?", id);
    db.audit(a.getName(), "COD_SETTLEMENT_REJECT", id);

    String shipperId = Db.text(row, "shipperId");
    if (!shipperId.isBlank()) {
      notifications.notifyUser(
          shipperId,
          "Phiếu quyết toán COD #" + id + " cần kiểm tra lại",
          "Lý do: " + reason + ". Các đơn trong phiếu đã được mở lại để bạn đối chiếu và nộp lại.",
          "DON_HANG",
          "/shipper/deliveries");
    }
    return decorateSettlement(db.one(SETTLEMENT_SELECT + " WHERE q.MaQuyetToan=?", id));
  }

  /** Danh sách hàng hoàn lỗi / chờ thanh lý (tự động đồng bộ dữ liệu lịch sử từ BienDongKho vào bảng KhoHangLoi). */
  @GetMapping("/staff/inventory/damaged")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public List<Map<String, Object>> damagedInventory() {
    return syncAndListDamagedItems();
  }

  /** Chủ shop chốt hướng xử lý cuối cho món hàng lỗi trong bảng KhoHangLoi (khóa FOR UPDATE chống hoàn tồn kho 2 lần). */
  @PostMapping("/admin/inventory/damaged/{id}/resolve")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> resolveDamagedItem(
      @PathVariable String id,
      @Valid @RequestBody DamagedResolution b,
      Authentication a) {
    var item = db.one(DAMAGED_SELECT + " WHERE k.MaHangLoi=? FOR UPDATE", id);
    Problem.require(
        "CHO_XU_LY_LOI".equals(Db.text(item, "disposition")),
        409,
        "ALREADY_RESOLVED",
        "Món hàng lỗi này đã được xử lý chốt trạng thái trước đó.");
    String variantId = Db.text(item, "variantId");
    String orderId = Db.text(item, "orderId");
    int qty = ((Number) item.getOrDefault("quantity", 1)).intValue();
    if ("PHUC_HOI_TON_KHO".equals(b.action())) {
      stock.move(
          variantId,
          qty,
          "NHAP_KHO_BO_SUNG",
          orderId.isBlank() ? null : orderId,
          a.getName(),
          "Phục hồi hàng hoàn sau sửa chữa/giặt ủi: " + b.note().trim());
    }
    BigDecimal recovered = b.recoveredAmount() == null ? BigDecimal.ZERO : b.recoveredAmount();
    db.exec(
        "UPDATE KhoHangLoi SET TrangThaiXuLy=?, SoTienThuHoi=?, GhiChu=?,"
            + " MaNguoiXuLy=?, ThoiGianXuLy=CURRENT_TIMESTAMP WHERE MaHangLoi=?",
        b.action(),
        recovered,
        b.note().trim(),
        a.getName(),
        id);
    db.audit(a.getName(), "DAMAGED_RESOLVE_" + b.action(), id);
    notifications.notifyRole(
        "ROLE_STAFF_WAREHOUSE",
        "Đã chốt xử lý hàng lỗi (" + VietnameseLabels.label(b.action()) + ")",
        "Chủ shop đã duyệt " + VietnameseLabels.label(b.action()) + " cho mã " + Db.text(item, "sku") + " (Đơn #" + orderId + ").",
        "CANH_BAO_KHO",
        "/warehouse/fulfillment?tab=handover");
    return db.one(DAMAGED_SELECT + " WHERE k.MaHangLoi=?", id);
  }

  /** Xác nhận đổi trả/nhận lại hàng tại quầy hoặc kho: hỗ trợ restock, lý do và tự ghi phiếu chi hoàn tiền mặt vào ca mở. */
  @PostMapping("/staff/orders/{id}/receive-return")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE','STAFF_CASHIER')")
  public Map<String, Object> returned(
      @PathVariable String id,
      @RequestParam(defaultValue = "true") boolean restock,
      @Valid @RequestBody(required = false) ReceiveReturnRequest body,
      Authentication a) {
    boolean effectiveRestock = (body != null && body.restock() != null) ? body.restock() : restock;
    String reason = body == null ? null : body.reason();
    String refundMethod = body == null ? null : body.refundMethod();
    return orders.cancel(id, a.getName(), false, true, effectiveRestock, reason, refundMethod);
  }

  /** Thu ngân sửa sai sót đơn tại quầy trong ca ĐANG MỞ (tên, SĐT, Tiền mặt <-> VietQR), bắt buộc lý do & bắn cảnh báo Admin. */
  @PatchMapping("/pos/orders/{id}")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> editPosOrder(
      @PathVariable String id,
      @Valid @RequestBody PosOrderEdit b,
      Authentication a) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    Problem.require("TAI_QUAY_POS".equals(Db.text(o, "KenhBanHang")), 409, "POS_ORDER_ONLY", "Chỉ hỗ trợ sửa nhanh đơn bán lẻ tại quầy POS.");
    Problem.require("HOAN_TAT".equals(Db.text(o, "TrangThaiDonHang")), 409, "ORDER_STATE_INVALID", "Chỉ có thể sửa đơn POS đang ở trạng thái Hoàn tất.");
    boolean isAdmin = has(a, "SHOP_ADMIN");
    String shiftId = Db.text(o, "MaCaLamViec");
    if (!isAdmin) {
      Problem.require(!shiftId.isBlank(), 409, "SHIFT_CLOSED", "Đơn không gắn ca mở hiện tại; vui lòng liên hệ Chủ shop.");
      var shRows = db.rows("SELECT MaThuNgan, TrangThaiCa FROM CaLamViecThuNgan WHERE MaCaLamViec=?", shiftId);
      Problem.require(
          !shRows.isEmpty()
              && "DANG_MO".equals(Db.text(shRows.getFirst(), "TrangThaiCa"))
              && a.getName().equals(Db.text(shRows.getFirst(), "MaThuNgan")),
          409,
          "SHIFT_CLOSED",
          "Chỉ được chỉnh sửa đơn thuộc ca làm việc ĐANG MỞ của bạn. Ca đã đóng cần Chủ shop xử lý.");
    }

    String cleanReason = b.reason().trim();
    List<String> updates = new ArrayList<>();
    List<Object> params = new ArrayList<>();
    List<String> changes = new ArrayList<>();

    if (b.recipientName() != null && !b.recipientName().isBlank()
        && !b.recipientName().trim().equals(Db.text(o, "TenNguoiNhan"))) {
      updates.add("TenNguoiNhan=?");
      params.add(b.recipientName().trim());
      changes.add("Tên: " + Db.text(o, "TenNguoiNhan") + " -> " + b.recipientName().trim());
    }
    if (b.phone() != null && !b.phone().isBlank()
        && !b.phone().trim().equals(Db.text(o, "SoDienThoaiNhan"))) {
      updates.add("SoDienThoaiNhan=?");
      params.add(b.phone().trim());
      changes.add("SĐT: " + Db.text(o, "SoDienThoaiNhan") + " -> " + b.phone().trim());
    }
    boolean paymentChanged = false;
    String oldPm = Db.text(o, "PhuongThucThanhToan");
    String newPm = b.paymentMethod() == null ? "" : b.paymentMethod().trim();
    if (!newPm.isBlank() && !newPm.equals(oldPm)) {
      Problem.require(
          Set.of("TIEN_MAT_TAI_QUAY", "VIETQR_TAI_QUAY").contains(oldPm),
          409,
          "PAYMENT_METHOD_LOCKED",
          "Chỉ hỗ trợ đổi phương thức cho đơn tiền mặt hoặc VietQR tại quầy.");
      if ("VIETQR_TAI_QUAY".equals(newPm)) {
        var totRow =
            db.one(
                "SELECT GREATEST(0, COALESCE((SELECT SUM(c.SoLuong * c.DonGiaLucDatHang) FROM ChiTietDonHang c WHERE c.MaDonHang=d.MaDonHang), 0)"
                    + " + d.PhiVanChuyen - d.TienGiamGia) AS total FROM DonHang d WHERE d.MaDonHang=?",
                id);
        BigDecimal orderTotal = Db.money(totRow, "total");
        Problem.require(
            orderTotal.compareTo(OrderService.VIETQR_MIN_AMOUNT) >= 0,
            422,
            "VIETQR_MIN_AMOUNT",
            "Không thể chuyển sang VietQR cho đơn có tổng thanh toán dưới 10.000đ.");
      }
      updates.add("PhuongThucThanhToan=?");
      params.add(newPm);
      paymentChanged = true;
      changes.add("PTTT: " + oldPm + " -> " + newPm);
      if (b.transactionRef() != null && !b.transactionRef().isBlank()) {
        updates.add("MaGiaoDichNgoai=?");
        params.add(b.transactionRef().trim());
        changes.add("Ref: " + b.transactionRef().trim());
      }
    }

    Problem.require(!updates.isEmpty(), 422, "NO_CHANGES", "Chưa có thay đổi nào cần cập nhật.");
    String prevNote = Db.text(o, "GhiChuDonHang");
    String auditNote = "[Sửa đơn POS: " + String.join(", ", changes) + " | Lý do: " + cleanReason + "]";
    String combinedNote = prevNote.isBlank() ? auditNote : (prevNote + " | " + auditNote);
    if (combinedNote.length() > 255) combinedNote = combinedNote.substring(0, 255);
    updates.add("GhiChuDonHang=?");
    params.add(combinedNote);
    params.add(id);

    db.exec("UPDATE DonHang SET " + String.join(", ", updates) + " WHERE MaDonHang=?", params.toArray());
    db.audit(a.getName(), "POS_ORDER_EDIT", id);
    if (paymentChanged && notifications != null) {
      var actorRow = db.rows("SELECT HoVaTen FROM NguoiDung WHERE MaNguoiDung=?", a.getName());
      String actorName = actorRow.isEmpty() ? a.getName() : Db.text(actorRow.getFirst(), "HoVaTen");
      notifications.notifyAdmins(
          "Cảnh báo đổi PTTT đơn POS #" + id,
          "Thu ngân " + actorName + " vừa đổi PTTT đơn #" + id + " từ "
              + VietnameseLabels.label(oldPm) + " sang " + VietnameseLabels.label(newPm)
              + ". Lý do: " + cleanReason + " — Vui lòng đối chiếu sao kê ngân hàng.",
          "DON_HANG",
          "/admin/dashboard?tab=governance&view=shift");
    }
    return orders.detail(id);
  }

  /** Danh sách phiếu Thu/Chi tiền mặt két ca POS. */
  @GetMapping("/pos/shifts/{shiftId}/cash-movements")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public List<Map<String, Object>> listShiftCashMovements(
      @PathVariable String shiftId, Authentication a) {
    var sh = db.one("SELECT MaThuNgan FROM CaLamViecThuNgan WHERE MaCaLamViec=?", shiftId);
    Problem.require(
        has(a, "SHOP_ADMIN") || a.getName().equals(Db.text(sh, "MaThuNgan")),
        403,
        "FORBIDDEN",
        "Bạn không có quyền xem sổ quỹ ca của thu ngân khác.");
    return fetchShiftCashMovements(shiftId);
  }

  /** Tạo phiếu Thu/Chi tiền mặt ngoài đơn trong ca POS đang mở (không ảnh hưởng Doanh thu). */
  @PostMapping("/pos/shifts/{shiftId}/cash-movements")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  @ResponseStatus(org.springframework.http.HttpStatus.CREATED)
  public Map<String, Object> createShiftCashMovement(
      @PathVariable String shiftId,
      @Valid @RequestBody CashMovementRequest b,
      Authentication a) {
    var sh = db.one("SELECT MaCaLamViec, MaThuNgan, TrangThaiCa FROM CaLamViecThuNgan WHERE MaCaLamViec=? FOR UPDATE", shiftId);
    Problem.require(
        has(a, "SHOP_ADMIN") || a.getName().equals(Db.text(sh, "MaThuNgan")),
        403,
        "FORBIDDEN",
        "Bạn chỉ được lập phiếu thu/chi cho ca làm việc của chính mình.");
    Problem.require(
        "DANG_MO".equals(Db.text(sh, "TrangThaiCa")),
        409,
        "SHIFT_CLOSED",
        "Ca làm việc đã đóng; không thể thêm phiếu thu/chi.");
    String id = db.nextId("TC");
    db.exec(
        "INSERT INTO PhieuThuChiCa(MaPhieuThuChi,MaCaLamViec,LoaiPhieu,HangMuc,SoTien,LyDo,MaNguoiTao)"
            + " VALUES(?,?,?,?,?,?,?)",
        id,
        shiftId,
        b.type(),
        b.category(),
        b.amount(),
        b.reason().trim(),
        a.getName());
    db.audit(a.getName(), "SHIFT_CASH_" + b.type(), id);
    return db.one(
        "SELECT p.MaPhieuThuChi AS id, p.MaCaLamViec AS shiftId, p.LoaiPhieu AS type, p.HangMuc AS category,"
            + " p.SoTien AS amount, p.MaDonHangLienQuan AS orderId, p.LyDo AS reason,"
            + " p.MaNguoiTao AS createdBy, COALESCE(u.HoVaTen, p.MaNguoiTao, '') AS createdByName,"
            + " p.ThoiGianTao AS createdAt"
            + " FROM PhieuThuChiCa p LEFT JOIN NguoiDung u ON u.MaNguoiDung=p.MaNguoiTao WHERE p.MaPhieuThuChi=?",
        id);
  }

  /** Xóa phiếu Thu/Chi nhập tay trong ca POS đang mở (khóa xóa phiếu hoàn tiền trả hàng tự sinh). */
  @DeleteMapping("/pos/shifts/{shiftId}/cash-movements/{id}")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> deleteShiftCashMovement(
      @PathVariable String shiftId, @PathVariable String id, Authentication a) {
    var sh = db.one("SELECT MaThuNgan, TrangThaiCa FROM CaLamViecThuNgan WHERE MaCaLamViec=? FOR UPDATE", shiftId);
    Problem.require(
        has(a, "SHOP_ADMIN") || a.getName().equals(Db.text(sh, "MaThuNgan")),
        403,
        "FORBIDDEN",
        "Không có quyền xóa phiếu của ca khác.");
    Problem.require("DANG_MO".equals(Db.text(sh, "TrangThaiCa")), 409, "SHIFT_CLOSED", "Ca làm việc đã đóng.");
    var slip = db.one("SELECT MaPhieuThuChi, HangMuc FROM PhieuThuChiCa WHERE MaPhieuThuChi=? AND MaCaLamViec=?", id, shiftId);
    Problem.require(
        !"HOAN_TIEN_TRA_HANG".equals(Db.text(slip, "HangMuc")),
        409,
        "SYSTEM_SLIP_LOCKED",
        "Không thể xóa phiếu chi hoàn tiền trả hàng được hệ thống tự động tạo.");
    db.exec("DELETE FROM PhieuThuChiCa WHERE MaPhieuThuChi=?", id);
    db.audit(a.getName(), "SHIFT_CASH_DELETE", id);
    return Map.of("deleted", true, "id", id);
  }

  /** Danh sách đối tác vận chuyển 3PL / đội xe gom hàng (Kho/Thu ngân lấy bản đang hoạt động; Admin xem được cả bản đã tắt). */
  @GetMapping("/staff/carriers")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE','STAFF_CASHIER')")
  public List<Map<String, Object>> carriers(
      Authentication a,
      @RequestParam(defaultValue = "false") boolean includeInactive) {
    boolean showAll = includeInactive && has(a, "SHOP_ADMIN");
    return db.rows(
        "SELECT d.MaDonViVanChuyen AS id, d.TenDonVi AS name, d.LoaiDichVu AS serviceType,"
            + " COALESCE(d.SoDienThoaiLienHe, '') AS contactPhone,"
            + " COALESCE(d.MauUrlTraCuu, '') AS trackingUrlTemplate,"
            + " (d.DangHoatDong = 1) AS active, d.NgayTao AS createdAt,"
            + " (SELECT COUNT(*) FROM DonHang o WHERE o.MaDonViVanChuyen = d.MaDonViVanChuyen) AS totalOrders,"
            + " (SELECT COUNT(*) FROM DonHang o WHERE o.MaDonViVanChuyen = d.MaDonViVanChuyen AND o.TrangThaiDonHang='DANG_GIAO_HANG') AS activeOrders"
            + " FROM DonViVanChuyen d"
            + (showAll ? "" : " WHERE d.DangHoatDong = 1")
            + " ORDER BY d.DangHoatDong DESC, d.MaDonViVanChuyen ASC");
  }

  /** Admin thêm mới đối tác vận chuyển 3PL / đội xe gom hàng (chỉ tạo 1 dòng cho mỗi đối tác, không add từng tài xế). */
  @PostMapping("/admin/carriers")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  @ResponseStatus(org.springframework.http.HttpStatus.CREATED)
  public Map<String, Object> createCarrier(@Valid @RequestBody CarrierRequest b, Authentication a) {
    String id = db.nextId("DV");
    String phone = b.contactPhone() == null ? "" : b.contactPhone().trim();
    String tpl = b.trackingUrlTemplate() == null ? "" : b.trackingUrlTemplate().trim();
    int active = (b.active() == null || b.active()) ? 1 : 0;
    db.exec(
        "INSERT INTO DonViVanChuyen(MaDonViVanChuyen,TenDonVi,LoaiDichVu,SoDienThoaiLienHe,MauUrlTraCuu,DangHoatDong)"
            + " VALUES(?,?,?,?,?,?)",
        id,
        b.name().trim(),
        b.serviceType(),
        phone.isBlank() ? null : phone,
        tpl.isBlank() ? null : tpl,
        active);
    db.audit(a.getName(), "CARRIER_CREATE", id);
    return db.one(
        "SELECT MaDonViVanChuyen AS id, TenDonVi AS name, LoaiDichVu AS serviceType,"
            + " COALESCE(SoDienThoaiLienHe, '') AS contactPhone, COALESCE(MauUrlTraCuu, '') AS trackingUrlTemplate,"
            + " (DangHoatDong = 1) AS active, NgayTao AS createdAt FROM DonViVanChuyen WHERE MaDonViVanChuyen=?",
        id);
  }

  /** Admin cập nhật thông tin đối tác vận chuyển 3PL. */
  @PutMapping("/admin/carriers/{id}")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> updateCarrier(
      @PathVariable String id, @Valid @RequestBody CarrierRequest b, Authentication a) {
    db.one("SELECT MaDonViVanChuyen FROM DonViVanChuyen WHERE MaDonViVanChuyen=? FOR UPDATE", id);
    String phone = b.contactPhone() == null ? "" : b.contactPhone().trim();
    String tpl = b.trackingUrlTemplate() == null ? "" : b.trackingUrlTemplate().trim();
    int active = (b.active() == null || b.active()) ? 1 : 0;
    db.exec(
        "UPDATE DonViVanChuyen SET TenDonVi=?, LoaiDichVu=?, SoDienThoaiLienHe=?, MauUrlTraCuu=?, DangHoatDong=?"
            + " WHERE MaDonViVanChuyen=?",
        b.name().trim(),
        b.serviceType(),
        phone.isBlank() ? null : phone,
        tpl.isBlank() ? null : tpl,
        active,
        id);
    db.audit(a.getName(), "CARRIER_UPDATE", id);
    return db.one(
        "SELECT MaDonViVanChuyen AS id, TenDonVi AS name, LoaiDichVu AS serviceType,"
            + " COALESCE(SoDienThoaiLienHe, '') AS contactPhone, COALESCE(MauUrlTraCuu, '') AS trackingUrlTemplate,"
            + " (DangHoatDong = 1) AS active, NgayTao AS createdAt FROM DonViVanChuyen WHERE MaDonViVanChuyen=?",
        id);
  }

  /** Admin bật/tắt trạng thái hợp tác của đối tác vận chuyển 3PL. */
  @PatchMapping("/admin/carriers/{id}/status")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> toggleCarrierStatus(
      @PathVariable String id, @Valid @RequestBody CarrierStatusRequest b, Authentication a) {
    Problem.require(
        db.exec("UPDATE DonViVanChuyen SET DangHoatDong=? WHERE MaDonViVanChuyen=?", b.active() ? 1 : 0, id) == 1,
        404,
        "NOT_FOUND",
        "Không tìm thấy đơn vị vận chuyển.");
    db.audit(a.getName(), "CARRIER_STATUS", id);
    return Map.of("updated", true, "id", id, "active", b.active());
  }

  /** Admin xóa đối tác vận chuyển (tự động khóa mềm nếu đã có đơn hàng từng bàn giao để bảo toàn lịch sử). */
  @DeleteMapping("/admin/carriers/{id}")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> deleteCarrier(@PathVariable String id, Authentication a) {
    db.one("SELECT MaDonViVanChuyen FROM DonViVanChuyen WHERE MaDonViVanChuyen=? FOR UPDATE", id);
    long used = db.count("SELECT COUNT(*) FROM DonHang WHERE MaDonViVanChuyen=?", id);
    if (used > 0) {
      db.exec("UPDATE DonViVanChuyen SET DangHoatDong=0 WHERE MaDonViVanChuyen=?", id);
      db.audit(a.getName(), "CARRIER_ARCHIVE", id);
      return Map.of(
          "deleted", false,
          "archived", true,
          "message", "Đối tác đã có " + used + " đơn hàng nên được chuyển sang trạng thái ngừng hợp tác để bảo toàn lịch sử.");
    }
    db.exec("DELETE FROM DonViVanChuyen WHERE MaDonViVanChuyen=?", id);
    db.audit(a.getName(), "CARRIER_DELETE", id);
    return Map.of("deleted", true, "id", id);
  }

  /** Danh mục kiểm kê theo dãy kệ thực tế trong kho từ bảng BienTheSanPham & SanPham. */
  @GetMapping("/staff/inventory/audit-zones")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public Map<String, Object> auditZones() {
    var rows = db.rows(
        "SELECT b.MaBienThe AS variantId, b.MaQuanLyHangHoa AS sku, p.TenSanPham AS ten, "
            + "b.KichCo AS size, b.TenMau AS mau, b.SoLuongTonKho AS book, "
            + "(SELECT COUNT(*) FROM BienDongKho m WHERE m.MaBienThe=b.MaBienThe) AS revision, "
            + "COALESCE(b.ViTriGiaKe, 'KHO-01') AS ke "
            + "FROM BienTheSanPham b "
            + "JOIN SanPham p ON p.MaSanPham = b.MaSanPham "
            + "ORDER BY b.ViTriGiaKe, b.MaQuanLyHangHoa");

    Map<String, List<Map<String, Object>>> grouped = new LinkedHashMap<>();
    for (var r : rows) {
      String ke = Db.text(r, "ke");
      String zoneKey = "A";
      var m = java.util.regex.Pattern.compile("(?:KE-)?([A-Z])").matcher(ke.toUpperCase(Locale.ROOT));
      if (m.find() && m.group(1) != null) {
        zoneKey = m.group(1);
      }
      grouped.computeIfAbsent(zoneKey, k -> new ArrayList<>()).add(r);
    }

    Map<String, Object> result = new LinkedHashMap<>();
    for (var e : grouped.entrySet()) {
      String key = e.getKey();
      String label = switch (key) {
        case "F" -> "DÃY KỆ F (THỜI TRANG NỮ / ÁO TOPS & VÁY)";
        case "M" -> "DÃY KỆ M (THỜI TRANG NAM / SƠ MI & QUẦN)";
        case "B" -> "DÃY KỆ B (QUẦN BOTTOMS)";
        default -> "DÃY KỆ " + key + " (KHO HÀNG TRUNG TÂM)";
      };
      result.put(key, Map.of("label", label, "items", e.getValue()));
    }
    return result;
  }

  /** Báo cáo Xuất - Nhập - Tồn từ BienTheSanPham và BienDongKho. */
  @GetMapping("/staff/inventory/summary")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public Map<String, Object> inventorySummary() {
    long tonCuoi = db.count("SELECT COALESCE(SUM(SoLuongTonKho), 0) FROM BienTheSanPham");
    long nhapMoi = db.count("SELECT COALESCE(SUM(SoLuongThayDoi), 0) FROM BienDongKho WHERE SoLuongThayDoi > 0");
    long xuatBan = db.count("SELECT COALESCE(SUM(ABS(SoLuongThayDoi)), 0) FROM BienDongKho WHERE SoLuongThayDoi < 0");
    long tonDau = Math.max(0, tonCuoi - nhapMoi + xuatBan);
    if (tonDau == 0 && tonCuoi > 0) tonDau = tonCuoi;
    return Map.of(
        "tonDau", tonDau,
        "nhapMoi", nhapMoi,
        "xuatBan", xuatBan,
        "tonCuoi", tonCuoi);
  }

  /** Admin hủy đơn chưa giao; lưu lý do hủy và không tự hoàn tiền khi chưa đối soát. */
  @PostMapping("/admin/orders/{id}/cancel")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> adminCancel(
      @PathVariable String id,
      @RequestBody(required = false) OrderController.CancelRequest b,
      Authentication a) {
    return orders.cancel(id, a.getName(), false, false, true, b == null ? null : b.reason(), null);
  }

  /** Mở ca; khóa cashier để không có hai ca mở đồng thời. */
  @PostMapping("/pos/shifts")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> open(@Valid @RequestBody ShiftMoney b, Authentication a) {
    db.one("SELECT MaNguoiDung FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE", a.getName());
    Problem.require(
        db.count(
                "SELECT COUNT(*) FROM CaLamViecThuNgan WHERE MaThuNgan=? AND TrangThaiCa='DANG_MO'",
                a.getName())
            == 0,
        409,
        "SHIFT_ALREADY_OPEN",
        "Bạn đã có ca đang mở.");
    String id = Db.id("CA");
    db.exec(
        "INSERT INTO CaLamViecThuNgan(MaCaLamViec,MaThuNgan,TienMatDauCa) VALUES(?,?,?)",
        id,
        a.getName(),
        b.amount());
    return Map.of("shiftId", id);
  }

  /** Đọc tổng doanh thu ca từ các đơn liên kết, không tin tổng client gửi lên. */
  @GetMapping("/pos/shifts/{id}")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> shift(@PathVariable String id, Authentication a) {
    var row =
        db.one(
            "SELECT MaCaLamViec AS shiftId,MaThuNgan AS cashierId,TienMatDauCa AS"
                + " openingCash,TienMatKiemDemThucTe AS countedCash,TrangThaiCa AS status FROM"
                + " CaLamViecThuNgan WHERE MaCaLamViec=?",
            id);
    Problem.require(
        has(a, "SHOP_ADMIN") || a.getName().equals(row.get("cashierId")),
        404,
        "NOT_FOUND",
        "Không có ca của bạn.");
    populateShiftFinancials(row);
    return row;
  }

  /** Kết ca đúng người mở, chặn đóng ca nếu còn phiếu tiền mặt COD chờ xác nhận, lưu tiền kiểm đếm và chờ chủ shop duyệt. */
  @PostMapping("/pos/shifts/{id}/close")
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  public Map<String, Object> close(
      @PathVariable String id, @Valid @RequestBody ShiftMoney b, Authentication a) {
    db.one("SELECT MaNguoiDung FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE", a.getName());
    long pendingCashCod =
        db.count(
            "SELECT COUNT(*) FROM QuyetToanCOD"
                + " WHERE TrangThai='CHO_THU_NGAN_XAC_NHAN' AND PhuongThucNop='TIEN_MAT'");
    Problem.require(
        pendingCashCod == 0,
        409,
        "PENDING_COD_SETTLEMENT",
        "Còn " + pendingCashCod + " phiếu nộp tiền mặt COD của shipper chờ xác nhận. Vui lòng xử lý trước khi kết ca.");
    Problem.require(
        db.exec(
                "UPDATE CaLamViecThuNgan SET"
                    + " TrangThaiCa='DA_DONG_CHO_DUYET',ThoiGianDongCa=CURRENT_TIMESTAMP,TienMatKiemDemThucTe=?,GhiChuKetCa=?"
                    + " WHERE MaCaLamViec=? AND MaThuNgan=? AND TrangThaiCa='DANG_MO'",
                b.amount(),
                b.note(),
                id,
                a.getName())
            == 1,
        409,
        "SHIFT_STATE_INVALID",
        "Ca không mở hoặc không thuộc bạn.");
    notifications.notifyAdmins(
        "Ca POS #" + id + " chờ duyệt kết ca",
        "Thu ngân " + a.getName() + " vừa đóng ca và nộp báo cáo kiểm đếm tiền két chờ phê duyệt.",
        "HE_THONG",
        "/admin/dashboard?tab=governance&view=shift");
    return shift(id, a);
  }

  /** Duyệt bàn giao ca sau khi đối soát. */
  @PostMapping("/admin/shifts/{id}/approve")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> approve(@PathVariable String id, Authentication a) {
    var existing = db.one("SELECT MaThuNgan FROM CaLamViecThuNgan WHERE MaCaLamViec=?", id);
    Problem.require(
        db.exec(
                "UPDATE CaLamViecThuNgan SET TrangThaiCa='DA_PHE_DUYET_BAN_GIAO' WHERE"
                    + " MaCaLamViec=? AND TrangThaiCa='DA_DONG_CHO_DUYET'",
                id)
            == 1,
        409,
        "SHIFT_STATE_INVALID",
        "Ca chưa chờ duyệt.");
    db.audit(a.getName(), "SHIFT_APPROVE", id);
    String cashierId = Db.text(existing, "MaThuNgan");
    if (!cashierId.isBlank() && !cashierId.equals(a.getName())) {
      notifications.notifyUser(
          cashierId,
          "Ca POS #" + id + " đã được phê duyệt bàn giao",
          "Chủ shop đã đối soát và phê duyệt biên bản kết ca #" + id + " của bạn.",
          "HE_THONG",
          "/pos/terminal?panel=shift");
    }
    return shift(id, a);
  }

  /** Bán tiền mặt tại quầy; JSON kết quả cung cấp dữ liệu hóa đơn cho FE in. */
  @PostMapping("/pos/orders")
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_CASHIER')")
  @ResponseStatus(org.springframework.http.HttpStatus.CREATED)
  public Map<String, Object> pos(
      @RequestHeader("Idempotency-Key") String key,
      @Valid @RequestBody OrderController.Checkout b,
      Authentication a) {
    Problem.require(
        b.addressId() == null, 422, "POS_INVALID", "Đơn POS không dùng địa chỉ giao hàng.");
    return orders.create(a.getName(), key, b, true);
  }

  /** Tạo voucher, chặn phần trăm lớn hơn 100 và thời gian đảo ngược. */
  @PostMapping("/admin/promotions")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  @ResponseStatus(org.springframework.http.HttpStatus.CREATED)
  public Map<String, Object> promotion(@Valid @RequestBody Promotion b) {
    Problem.require(
        b.endsAt().isAfter(b.startsAt())
            && (!b.type().equals("PHAN_TRAM") || b.value().compareTo(BigDecimal.valueOf(100)) <= 0),
        422,
        "PROMOTION_INVALID",
        "Thời gian hoặc giá trị voucher không hợp lệ.");
    String id = Db.id("KM");
    db.exec(
        "INSERT INTO"
            + " KhuyenMai(MaKhuyenMai,MaPhieuGiamGia,TenChuongTrinh,LoaiGiamGia,GiaTriGiam,GiaTriDonHangToiThieu,GiamToiDa,SoLuongPhatHanh,NgayBatDau,NgayKetThuc)"
            + " VALUES(?,?,?,?,?,?,?,?,?,?)",
        id,
        b.code(),
        b.name(),
        b.type(),
        b.value(),
        b.minimumTotal(),
        b.maxDiscount(),
        b.quantity(),
        java.sql.Timestamp.from(b.startsAt()),
        java.sql.Timestamp.from(b.endsAt()));
    return Map.of("promotionId", id);
  }

  /** Danh sách toàn bộ chương trình khuyến mãi cho chủ shop quản lý đa kênh. */
  @GetMapping("/admin/promotions")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public List<Map<String, Object>> adminPromotions() {
    return db.rows(
        "SELECT MaKhuyenMai AS promotionId, MaPhieuGiamGia AS code, TenChuongTrinh AS name, "
            + "LoaiGiamGia AS type, GiaTriGiam AS value, GiaTriDonHangToiThieu AS minimumTotal, "
            + "GiamToiDa AS maxDiscount, SoLuongPhatHanh AS quantity, SoLuongDaDung AS used, "
            + "NgayBatDau AS startsAt, NgayKetThuc AS expiresAt, TrangThai AS status "
            + "FROM KhuyenMai ORDER BY NgayBatDau DESC, MaKhuyenMai DESC");
  }

  /** Dừng voucher mà vẫn giữ lịch sử đơn đã áp dụng. */
  @DeleteMapping("/admin/promotions/{id}")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> stopPromotion(@PathVariable String id) {
    Problem.require(
        db.exec("UPDATE KhuyenMai SET TrangThai='TAM_DUNG' WHERE MaKhuyenMai=?", id) == 1,
        404,
        "NOT_FOUND",
        "Không có voucher.");
    return Map.of("paused", true);
  }

  public record PromotionStatusRequest(
      @NotBlank @Pattern(regexp = "^(DANG_DIEN_RA|TAM_DUNG|KET_THUC)$") String status) {}

  /** Chuyển trạng thái voucher trực tiếp từ dropdown quản trị (DANG_DIEN_RA / TAM_DUNG / KET_THUC). */
  @PatchMapping("/admin/promotions/{id}/status")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> updatePromotionStatus(
      @PathVariable String id,
      @Valid @RequestBody PromotionStatusRequest b,
      Authentication a) {
    Problem.require(
        db.exec("UPDATE KhuyenMai SET TrangThai=? WHERE MaKhuyenMai=?", b.status(), id) == 1,
        404,
        "NOT_FOUND",
        "Không có voucher.");
    db.audit(a.getName(), "PROMOTION_STATUS_" + b.status(), id);
    return Map.of("promotionId", id, "status", b.status());
  }

  /** Cập nhật thông tin giao hàng/người nhận/ghi chú đơn hàng cho admin. */
  @PatchMapping("/admin/orders/{id}")
  @Transactional
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> updateOrder(
      @PathVariable String id, @Valid @RequestBody UpdateOrder b, Authentication a) {
    var order = db.one("SELECT MaDonHang, TrangThaiDonHang FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    Problem.require(!order.isEmpty(), 404, "NOT_FOUND", "Không tìm thấy đơn hàng.");
    Problem.require(b.status() == null || b.status().equals(order.get("TrangThaiDonHang")),
        409, "ORDER_STATE_INVALID", "Dùng thao tác nghiệp vụ để chuyển trạng thái đơn.");

    List<String> updates = new ArrayList<>();
    List<Object> params = new ArrayList<>();

    if (b.recipientName() != null && !b.recipientName().isBlank()) {
      updates.add("TenNguoiNhan=?");
      params.add(b.recipientName());
    }
    if (b.phone() != null && !b.phone().isBlank()) {
      updates.add("SoDienThoaiNhan=?");
      params.add(b.phone());
    }
    if (b.address() != null && !b.address().isBlank()) {
      updates.add("DiaChiGiaoChiTiet=?");
      params.add(b.address());
    }
    if (b.note() != null) {
      updates.add("GhiChuDonHang=?");
      params.add(b.note());
    }
    if (!updates.isEmpty()) {
      params.add(id);
      db.exec("UPDATE DonHang SET " + String.join(", ", updates) + " WHERE MaDonHang=?", params.toArray());
      db.audit(a.getName(), "ORDER_UPDATE", id);
    }

    return Map.of("updated", true, "orderId", id);
  }

  @PostMapping("/admin/orders/{id}/confirm-payment")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public synchronized Map<String, Object> confirmPayment(
      @PathVariable String id, @Valid @RequestBody PaymentConfirmation body) {
    return orders.markPaidOnline(id, body.transactionRef().trim());
  }

  /** Danh sách ca làm việc thu ngân POS cho chủ shop theo dõi và duyệt bàn giao két (kèm cashSales & expectedCash thật). */
  @GetMapping("/admin/shifts")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public List<Map<String, Object>> adminShifts(
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "50") int size) {
    var rows =
        db.rows(
            "SELECT c.MaCaLamViec AS shiftId, c.MaThuNgan AS cashierId, "
                + "COALESCE(u.HoVaTen, u.TenDangNhap) AS cashierName, "
                + "c.ThoiGianMoCa AS openedAt, c.ThoiGianDongCa AS closedAt, "
                + "c.TienMatDauCa AS openingCash, c.TienMatKiemDemThucTe AS countedCash, "
                + "c.TrangThaiCa AS status, c.GhiChuKetCa AS note "
                + "FROM CaLamViecThuNgan c "
                + "LEFT JOIN NguoiDung u ON u.MaNguoiDung = c.MaThuNgan "
                + "ORDER BY c.ThoiGianMoCa DESC LIMIT ? OFFSET ?",
            size,
            Db.offset(page, size));
    for (var row : rows) {
      populateShiftFinancials(row);
    }
    return rows;
  }

  /** Yêu cầu đếm lại / từ chối duyệt ca: đặt lại ThoiGianDongCa=NULL để không bỏ sót đơn phát sinh sau khi mở lại. */
  @PostMapping("/admin/shifts/{id}/reject")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> rejectShift(@PathVariable String id, Authentication a) {
    Problem.require(
        db.exec(
                "UPDATE CaLamViecThuNgan SET TrangThaiCa='DANG_MO', ThoiGianDongCa=NULL WHERE"
                    + " MaCaLamViec=? AND TrangThaiCa='DA_DONG_CHO_DUYET'",
                id)
            == 1,
        409,
        "SHIFT_STATE_INVALID",
        "Ca không ở trạng thái chờ duyệt.");
    db.audit(a.getName(), "SHIFT_REJECT", id);
    return Map.of("rejected", true);
  }

  /** Danh sách biến động kho toàn hệ thống cho chủ shop kiểm tra và đối soát. */
  @GetMapping("/admin/inventory/movements")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public List<Map<String, Object>> adminMovements(
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "50") int size) {
    return db.rows(
        "SELECT b.MaBienDong AS movementId, b.MaBienThe AS variantId, "
            + "COALESCE(s.TenSanPham, 'Sản phẩm') AS productName, "
            + "bt.KichCo AS size, bt.TenMau AS color, "
            + "b.LoaiBienDong AS type, b.SoLuongThayDoi AS delta, "
            + "b.SoLuongTonTruoc AS beforeStock, b.SoLuongTonSau AS afterStock, "
            + "b.MaThamChieu AS referenceId, b.GhiChu AS reason, "
            + "CASE WHEN b.LoaiBienDong IN ('XUAT_KHO_GIAO_HANG','NHAP_KHO_HANG_HOAN')"
            + " THEN (SELECT c.SoLuong FROM ChiTietDonHang c WHERE c.MaDonHang=b.MaThamChieu"
            + " AND c.MaBienThe=b.MaBienThe LIMIT 1) ELSE ABS(b.SoLuongThayDoi) END AS quantity, "
            + "b.MaNhanVienThucHien AS performerId, COALESCE(u.HoVaTen, b.MaNhanVienThucHien) AS performerName, "
            + "b.NgayThucHien AS createdAt "
            + "FROM BienDongKho b "
            + "LEFT JOIN BienTheSanPham bt ON bt.MaBienThe = b.MaBienThe "
            + "LEFT JOIN SanPham s ON s.MaSanPham = bt.MaSanPham "
            + "LEFT JOIN NguoiDung u ON u.MaNguoiDung = b.MaNhanVienThucHien "
            + "ORDER BY b.NgayThucHien DESC LIMIT ? OFFSET ?",
        size,
        Db.offset(page, size));
  }

  /** Nhật ký kiểm toán hành vi trọng yếu toàn hệ thống từ các bảng CSDL MySQL (BienDongKho, CaLamViecThuNgan, DonHang). */
  @GetMapping("/admin/audit-logs")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public List<Map<String, Object>> adminAuditLogs(
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "100") int size) {
    var rows =
        db.rows(
            "SELECT log.id, log.time, log.actor, log.action, log.reason "
                + "FROM ("
                + "  SELECT b.MaBienDong AS id, "
                + "         DATE_FORMAT(b.NgayThucHien, '%d/%m/%Y %H:%i') AS time, "
                + "         CONCAT(COALESCE(u.HoVaTen, u.TenDangNhap, 'Thủ kho'), ' · ', COALESCE(b.MaNhanVienThucHien, 'Hệ thống')) AS actor, "
                + "         CONCAT('Biến động kho [', b.LoaiBienDong, ']: ', (CASE WHEN b.SoLuongThayDoi > 0 THEN '+' ELSE '' END), b.SoLuongThayDoi, ' cái') AS action, "
                + "         CONCAT('Mã SKU: ', COALESCE(bt.MaQuanLyHangHoa, b.MaBienThe), ' · Lý do: ', COALESCE(b.GhiChu, 'Cân bằng tồn kho')) AS reason, "
                + "         b.NgayThucHien AS sortTime "
                + "  FROM BienDongKho b "
                + "  LEFT JOIN NguoiDung u ON u.MaNguoiDung = b.MaNhanVienThucHien "
                + "  LEFT JOIN BienTheSanPham bt ON bt.MaBienThe = b.MaBienThe "
                + "  UNION ALL "
                + "  SELECT c.MaCaLamViec AS id, "
                + "         DATE_FORMAT(COALESCE(c.ThoiGianDongCa, c.ThoiGianMoCa), '%d/%m/%Y %H:%i') AS time, "
                + "         CONCAT(COALESCE(u.HoVaTen, u.TenDangNhap, 'Thu ngân'), ' · ', c.MaThuNgan) AS actor, "
                + "         CONCAT('Quản lý ca POS [', c.TrangThaiCa, ']') AS action, "
                + "         CONCAT('Đầu ca: ', FORMAT(c.TienMatDauCa, 0), 'đ · Thực tế đếm: ', COALESCE(CONCAT(FORMAT(c.TienMatKiemDemThucTe, 0), 'đ'), 'Chưa kết ca'), ' · ', COALESCE(c.GhiChuKetCa, '')) AS reason, "
                + "         COALESCE(c.ThoiGianDongCa, c.ThoiGianMoCa) AS sortTime "
                + "  FROM CaLamViecThuNgan c "
                + "  LEFT JOIN NguoiDung u ON u.MaNguoiDung = c.MaThuNgan "
                + "  UNION ALL "
                + "  SELECT d.MaDonHang AS id, "
                + "         DATE_FORMAT(d.NgayCapNhat, '%d/%m/%Y %H:%i') AS time, "
                + "         CONCAT(COALESCE(u.HoVaTen, 'Khách hàng / Hệ thống'), ' · ', COALESCE(d.MaThuNgan, d.MaNguoiDung, 'Hệ thống')) AS actor, "
                + "         CONCAT('Cập nhật đơn hàng [', d.TrangThaiDonHang, ']') AS action, "
                + "         CONCAT('Kênh: ', d.KenhBanHang, ' · Phương thức: ', d.PhuongThucThanhToan, ' · ', COALESCE(d.GhiChuDonHang, '')) AS reason, "
                + "         d.NgayCapNhat AS sortTime "
                + "  FROM DonHang d "
                + "  LEFT JOIN NguoiDung u ON u.MaNguoiDung = COALESCE(d.MaThuNgan, d.MaNguoiDung) "
                + "  WHERE d.TrangThaiDonHang IN ('DA_HUY', 'TRA_HANG', 'HOAN_TAT') "
                + ") AS log "
                + "ORDER BY log.sortTime DESC LIMIT ? OFFSET ?",
            size,
            Db.offset(page, size));
    return rows.stream()
        .map(
            r -> {
              var copy = new LinkedHashMap<>(r);
              copy.put("action", VietnameseLabels.replaceCodes(Db.text(r, "action")));
              copy.put("reason", VietnameseLabels.replaceCodes(Db.text(r, "reason")));
              return (Map<String, Object>) copy;
            })
        .toList();
  }

  /** Thống kê doanh thu & đối soát tài chính theo kỳ lọc (from..to) gồm đủ 5 PTTT và so sánh Tiền mặt vs Chuyển khoản theo ngày. */
  public Map<String, Object> financeReport() {
    return financeReport(null, null);
  }

  @GetMapping("/admin/reports/finance")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> financeReport(
      @RequestParam(required = false) String from,
      @RequestParam(required = false) String to) {
    String cleanFrom = (from != null && from.matches("^\\d{4}-\\d{2}-\\d{2}$")) ? from : null;
    String cleanTo = (to != null && to.matches("^\\d{4}-\\d{2}-\\d{2}$")) ? to : null;
    StringBuilder dateFilter = new StringBuilder();
    List<Object> dateParams = new ArrayList<>();
    if (cleanFrom != null) {
      dateFilter.append(" AND DATE(d.NgayTao) >= ?");
      dateParams.add(cleanFrom);
    }
    if (cleanTo != null) {
      dateFilter.append(" AND DATE(d.NgayTao) <= ?");
      dateParams.add(cleanTo);
    }
    Object[] dArgs = dateParams.toArray();
    String df = dateFilter.toString();

    List<Map<String, Object>> daily =
        db.rows(
            "SELECT DATE_FORMAT(d.NgayTao, '%Y-%m-%d') AS day, "
                + "COALESCE(SUM(CASE WHEN d.KenhBanHang='ONLINE_APP' THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS online, "
                + "COALESCE(SUM(CASE WHEN d.KenhBanHang='TAI_QUAY_POS' THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS pos, "
                + "COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total, "
                + "COUNT(d.MaDonHang) AS orderCount "
                + "FROM DonHang d "
                + "LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT'" + df
                + " GROUP BY DATE_FORMAT(d.NgayTao, '%Y-%m-%d') "
                + "ORDER BY day ASC",
            dArgs);

    List<Map<String, Object>> dailyCashVsTransfer =
        db.rows(
            "SELECT DATE_FORMAT(d.NgayTao, '%Y-%m-%d') AS day, "
                + "COALESCE(SUM(CASE WHEN d.PhuongThucThanhToan IN ('TIEN_MAT_TAI_QUAY','COD_TIEN_MAT_KHI_NHAN') THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS cash, "
                + "COALESCE(SUM(CASE WHEN d.PhuongThucThanhToan IN ('VIETQR_CHUYEN_KHOAN_ONLINE','VIETQR_TAI_QUAY','COD_VIETQR_KHI_NHAN') THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS transfer "
                + "FROM DonHang d "
                + "LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT'" + df
                + " GROUP BY DATE_FORMAT(d.NgayTao, '%Y-%m-%d') "
                + "ORDER BY day ASC",
            dArgs);

    List<Map<String, Object>> hourly =
        db.rows(
            "SELECT DATE_FORMAT(d.NgayTao, '%H') AS hour, "
                + "COALESCE(SUM(CASE WHEN d.KenhBanHang='ONLINE_APP' THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS online, "
                + "COALESCE(SUM(CASE WHEN d.KenhBanHang='TAI_QUAY_POS' THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS pos, "
                + "COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total, "
                + "COUNT(d.MaDonHang) AS orderCount "
                + "FROM DonHang d "
                + "LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT' "
                + "AND DATE(d.NgayTao) = CURRENT_DATE() "
                + "GROUP BY DATE_FORMAT(d.NgayTao, '%H') "
                + "ORDER BY hour ASC");

    List<Map<String, Object>> monthly =
        db.rows(
            "SELECT DATE_FORMAT(d.NgayTao, '%Y-%m') AS month, "
                + "DATE_FORMAT(d.NgayTao, 'Tháng %m/%Y') AS label, "
                + "COALESCE(SUM(CASE WHEN d.KenhBanHang='ONLINE_APP' THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS online, "
                + "COALESCE(SUM(CASE WHEN d.KenhBanHang='TAI_QUAY_POS' THEN (COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END), 0) AS pos, "
                + "COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total, "
                + "COUNT(d.MaDonHang) AS orderCount "
                + "FROM DonHang d "
                + "LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT'" + df
                + " GROUP BY DATE_FORMAT(d.NgayTao, '%Y-%m'), DATE_FORMAT(d.NgayTao, 'Tháng %m/%Y') "
                + "ORDER BY month ASC",
            dArgs);

    List<Map<String, Object>> payments =
        db.rows(
            "SELECT d.PhuongThucThanhToan AS method, "
                + "COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total, "
                + "COUNT(d.MaDonHang) AS orderCount "
                + "FROM DonHang d "
                + "LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT'" + df
                + " GROUP BY d.PhuongThucThanhToan",
            dArgs);

    String customerTierExpr =
        "CASE WHEN d.MaNguoiDung IS NULL OR EXISTS ("
            + "SELECT 1 FROM NguoiDung_VaiTro nv JOIN VaiTro vt ON vt.MaVaiTro=nv.MaVaiTro"
            + " WHERE nv.MaNguoiDung=d.MaNguoiDung AND vt.TenVaiTro='ROLE_WALK_IN_CUSTOMER'"
            + ") THEN 'VANG_LAI' ELSE COALESCE(u.HangThanhVien, 'VANG_LAI') END";
    List<Map<String, Object>> customers =
        db.rows(
            "SELECT t.tier, COUNT(DISTINCT t.orderId) AS orderCount, COALESCE(SUM(t.revenue), 0) AS totalRevenue "
                + "FROM ("
                + "SELECT " + customerTierExpr + " AS tier, "
                + "d.MaDonHang AS orderId, "
                + "(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia) AS revenue "
                + "FROM DonHang d "
                + "LEFT JOIN NguoiDung u ON u.MaNguoiDung = d.MaNguoiDung "
                + "LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT'" + df
                + ") t "
                + "GROUP BY t.tier",
            dArgs);

    long totalOrders = db.count("SELECT COUNT(*) FROM DonHang d WHERE 1=1" + df, dArgs);
    long returnedOrders = db.count("SELECT COUNT(*) FROM DonHang d WHERE d.TrangThaiDonHang='TRA_HANG'" + df, dArgs);
    long completedOrders = db.count("SELECT COUNT(*) FROM DonHang d WHERE d.TrangThaiDonHang='HOAN_TAT'" + df, dArgs);
    long editedPosOrdersCount =
        db.count(
            "SELECT COUNT(*) FROM DonHang d WHERE d.KenhBanHang='TAI_QUAY_POS' AND d.GhiChuDonHang LIKE '%Sửa đơn POS%'" + df,
            dArgs);
    double returnRate =
        totalOrders > 0
            ? Math.round(((double) returnedOrders / totalOrders) * 1000.0) / 10.0
            : 0.0;

    var qrExpected =
        db.one(
            "SELECT COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total "
                + "FROM DonHang d LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT' AND d.PhuongThucThanhToan IN ('VIETQR_CHUYEN_KHOAN_ONLINE', 'VIETQR_TAI_QUAY', 'COD_VIETQR_KHI_NHAN')" + df,
            dArgs);
    var qrActual =
        db.one(
            "SELECT COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total "
                + "FROM DonHang d LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT' AND d.PhuongThucThanhToan IN ('VIETQR_CHUYEN_KHOAN_ONLINE', 'VIETQR_TAI_QUAY', 'COD_VIETQR_KHI_NHAN') AND d.TrangThaiThanhToan='DA_THANH_TOAN'" + df,
            dArgs);

    var cashExpected =
        db.one(
            "SELECT COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total "
                + "FROM DonHang d LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT' AND d.PhuongThucThanhToan='TIEN_MAT_TAI_QUAY'" + df,
            dArgs);
    String shiftDateFilter = df.replace("d.NgayTao", "c.ThoiGianMoCa");
    // Tiền mặt POS thực tế phải trừ vốn đầu ca (TienMatDauCa), COD shipper nộp và bù trừ Thu/Chi ngoài đơn để không đếm trùng 2 lần.
    List<Object> cashActParams = new ArrayList<>();
    cashActParams.addAll(dateParams);
    cashActParams.addAll(dateParams);
    cashActParams.addAll(dateParams);
    cashActParams.addAll(dateParams);
    var cashActualRow =
        db.one(
            "SELECT COALESCE("
                + "(SELECT SUM(c.TienMatKiemDemThucTe - c.TienMatDauCa) "
                + " - COALESCE((SELECT SUM(q.TongTienNop) FROM QuyetToanCOD q "
                + "   JOIN CaLamViecThuNgan c2 ON c2.MaCaLamViec=q.MaCaLamViec "
                + "   WHERE q.TrangThai='DA_QUYET_TOAN' AND q.PhuongThucNop='TIEN_MAT' "
                + "   AND c2.TienMatKiemDemThucTe IS NOT NULL" + shiftDateFilter.replace("c.", "c2.") + "), 0) "
                + " - COALESCE((SELECT SUM(CASE WHEN pt.LoaiPhieu='THU' THEN pt.SoTien ELSE -pt.SoTien END) FROM PhieuThuChiCa pt "
                + "   JOIN CaLamViecThuNgan c3 ON c3.MaCaLamViec=pt.MaCaLamViec "
                + "   WHERE c3.TienMatKiemDemThucTe IS NOT NULL" + shiftDateFilter.replace("c.", "c3.") + "), 0) "
                + "FROM CaLamViecThuNgan c WHERE c.TienMatKiemDemThucTe IS NOT NULL" + shiftDateFilter + "), "
                + "(SELECT COALESCE(SUM(COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia), 0) "
                + "FROM DonHang d LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT' AND d.PhuongThucThanhToan='TIEN_MAT_TAI_QUAY'" + df + ")) AS total",
            cashActParams.toArray());
    BigDecimal cashActualVal = Db.money(cashActualRow, "total").max(BigDecimal.ZERO);

    var codExpectedRow =
        db.one(
            "SELECT COALESCE(SUM(CASE WHEN d.MaDonViVanChuyen IS NULL THEN COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia ELSE 0 END), 0) AS total,"
                + " COALESCE(SUM(CASE WHEN d.MaDonViVanChuyen IS NOT NULL THEN COALESCE(ct.subtotal, 0) + d.PhiVanChuyen - d.TienGiamGia ELSE 0 END), 0) AS total3pl "
                + "FROM DonHang d LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang "
                + "WHERE d.TrangThaiDonHang='HOAN_TAT' AND d.PhuongThucThanhToan='COD_TIEN_MAT_KHI_NHAN'" + df,
            dArgs);
    String codDateFilter = df.replace("d.NgayTao", "ThoiGianTao");
    var codSettlementTotals =
        db.one(
            "SELECT COALESCE(SUM(CASE WHEN TrangThai='DA_QUYET_TOAN' THEN TongTienNop ELSE 0 END), 0) AS confirmed,"
                + " COALESCE(SUM(CASE WHEN TrangThai='CHO_THU_NGAN_XAC_NHAN' THEN TongTienNop ELSE 0 END), 0) AS pending"
                + " FROM QuyetToanCOD WHERE 1=1" + codDateFilter,
            dArgs);
    BigDecimal codExpectedVal = Db.money(codExpectedRow, "total").max(BigDecimal.ZERO);
    BigDecimal cod3plVal = Db.money(codExpectedRow, "total3pl").max(BigDecimal.ZERO);
    BigDecimal codConfirmedVal = Db.money(codSettlementTotals, "confirmed");
    BigDecimal codPendingVal = Db.money(codSettlementTotals, "pending");
    BigDecimal qrExpVal = Db.money(qrExpected, "total");
    BigDecimal qrActVal = Db.money(qrActual, "total");

    List<Map<String, Object>> flows = new ArrayList<>();
    flows.add(
        Map.of(
            "id", "qr",
            "label", "VietQR Online & Tại quầy",
            "source", "Sao kê ngân hàng (gồm cả COD VietQR khi nhận)",
            "expected", qrExpVal,
            "actual", qrActVal));
    flows.add(
        Map.of(
            "id", "cash",
            "label", "Tiền mặt két POS",
            "source", "Biên bản kết ca thu ngân (đã trừ đầu ca, COD & thu/chi ngoài đơn)",
            "expected", cashExpected.getOrDefault("total", 0),
            "actual", cashActualVal));
    flows.add(
        Map.of(
            "id", "cod",
            "label", "Tiền COD Shipper nộp",
            "source", "Phiếu quyết toán COD đã xác nhận",
            "expected", codExpectedVal,
            "actual", codConfirmedVal,
            "pending", codPendingVal));
    if (cod3plVal.compareTo(BigDecimal.ZERO) > 0) {
      flows.add(
          Map.of(
              "id", "cod_3pl",
              "label", "Tiền COD Đối tác vận chuyển 3PL",
              "source", "Đơn 3PL đã hoàn tất (đối soát trực tiếp với ĐVVC)",
              "expected", cod3plVal,
              "actual", cod3plVal));
    }

    Map<String, Object> result = new LinkedHashMap<>();
    result.put("daily", daily);
    result.put("dailyCashVsTransfer", dailyCashVsTransfer);
    result.put("hourly", hourly);
    result.put("monthly", monthly);
    result.put("payments", payments);
    result.put("customers", customers);
    result.put("flows", flows);
    result.put("returnRate", returnRate);
    result.put("totalOrders", totalOrders);
    result.put("completedOrders", completedOrders);
    result.put("returnedOrders", returnedOrders);
    result.put("editedPosOrdersCount", editedPosOrdersCount);
    result.put("from", cleanFrom);
    result.put("to", cleanTo);
    return result;
  }

  /** Phân tích VTON & AI chuyển đổi thực tế từ MySQL (PhienThuDoAo, GoiYPhoiDo, DonHang, ChiTietDonHang). */
  @GetMapping("/admin/reports/vton")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> vtonReport(@RequestParam(defaultValue = "30") int days) {
    int windowDays = Math.max(1, Math.min(365, days));
    var sessionSummary =
        db.one(
            "SELECT COUNT(*) AS totalSessions,"
                + " SUM(CASE WHEN TrangThaiPhien='THANH_CONG' THEN 1 ELSE 0 END) AS completedSessions,"
                + " SUM(CASE WHEN TrangThaiPhien='THAT_BAI' THEN 1 ELSE 0 END) AS failedSessions,"
                + " SUM(CASE WHEN DiemTongThe IS NOT NULL THEN 1 ELSE 0 END) AS scoredSessions,"
                + " COALESCE(ROUND(AVG(DiemTongThe), 1), 0) AS avgScore"
                + " FROM PhienThuDoAo"
                + " WHERE ThoiGianKhoiTao >= CURRENT_TIMESTAMP - INTERVAL ? DAY",
            windowDays);

    long totalSessions = ((Number) sessionSummary.getOrDefault("totalSessions", 0)).longValue();
    long completedSessions =
        sessionSummary.get("completedSessions") == null
            ? 0L
            : ((Number) sessionSummary.get("completedSessions")).longValue();
    long failedSessions =
        sessionSummary.get("failedSessions") == null
            ? 0L
            : ((Number) sessionSummary.get("failedSessions")).longValue();
    long scoredSessions =
        sessionSummary.get("scoredSessions") == null
            ? 0L
            : ((Number) sessionSummary.get("scoredSessions")).longValue();

    var interactionRows =
        db.rows(
            "SELECT g.TrangThaiTuongTac AS status, COUNT(*) AS cnt"
                + " FROM GoiYPhoiDo g JOIN PhienThuDoAo p ON p.MaPhienThuDo = g.MaPhienThuDo"
                + " WHERE p.ThoiGianKhoiTao >= CURRENT_TIMESTAMP - INTERVAL ? DAY"
                + " GROUP BY g.TrangThaiTuongTac",
            windowDays);
    var interactions = new LinkedHashMap<String, Long>();
    interactions.put("CHUA_XEM", 0L);
    interactions.put("DA_THU_THEM", 0L);
    interactions.put("DA_THEM_GIO_HANG", 0L);
    interactions.put("DA_MUA", 0L);
    for (var ir : interactionRows) {
      interactions.put(Db.text(ir, "status"), ((Number) ir.get("cnt")).longValue());
    }
    long interactedCount =
        interactions.get("DA_THU_THEM")
            + interactions.get("DA_THEM_GIO_HANG")
            + interactions.get("DA_MUA");

    var abRows =
        db.rows(
            "SELECT t.grp,"
                + " COUNT(*) AS orderCount,"
                + " SUM(t.isCompleted) AS completedCount,"
                + " SUM(t.isReturned) AS returnedCount,"
                + " COALESCE(SUM(t.revenue), 0) AS revenue"
                + " FROM ("
                + "SELECT CASE WHEN EXISTS (SELECT 1 FROM ChiTietDonHang c WHERE c.MaDonHang=d.MaDonHang AND c.MaPhienThuDo IS NOT NULL)"
                + " THEN 'VTON' ELSE 'NON_VTON' END AS grp,"
                + " CASE WHEN d.TrangThaiDonHang='HOAN_TAT' THEN 1 ELSE 0 END AS isCompleted,"
                + " CASE WHEN d.TrangThaiDonHang='TRA_HANG' THEN 1 ELSE 0 END AS isReturned,"
                + " CASE WHEN d.TrangThaiDonHang='HOAN_TAT' THEN (COALESCE(ct.subtotal,0) + d.PhiVanChuyen - d.TienGiamGia) ELSE 0 END AS revenue"
                + " FROM DonHang d"
                + " LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang"
                + " WHERE d.NgayTao >= CURRENT_TIMESTAMP - INTERVAL ? DAY AND d.TrangThaiDonHang <> 'DA_HUY'"
                + ") t"
                + " GROUP BY t.grp",
            windowDays);
    Map<String, Object> vtonAb = emptyAbBucket();
    Map<String, Object> nonVtonAb = emptyAbBucket();
    for (var row : abRows) {
      long ordersCount = ((Number) row.getOrDefault("orderCount", 0)).longValue();
      long compCount = row.get("completedCount") == null ? 0L : ((Number) row.get("completedCount")).longValue();
      long retCount = row.get("returnedCount") == null ? 0L : ((Number) row.get("returnedCount")).longValue();
      BigDecimal rev = Db.money(row, "revenue");
      double retRate = ordersCount > 0 ? Math.round(((double) retCount / ordersCount) * 1000.0) / 10.0 : 0.0;
      long aov = compCount > 0 ? rev.divide(BigDecimal.valueOf(compCount), 0, java.math.RoundingMode.HALF_UP).longValue() : 0L;
      var bucket = new LinkedHashMap<String, Object>();
      bucket.put("orderCount", ordersCount);
      bucket.put("completedCount", compCount);
      bucket.put("returnedCount", retCount);
      bucket.put("returnRate", retRate);
      bucket.put("revenue", rev);
      bucket.put("avgOrderValue", aov);
      if ("VTON".equals(row.get("grp"))) vtonAb = bucket;
      else nonVtonAb = bucket;
    }

    long vtonOrdersCount = ((Number) vtonAb.get("orderCount")).longValue();
    var crossSellRow =
        db.one(
            "SELECT COUNT(DISTINCT ct.MaChiTietDonHang) AS lineCount,"
                + " COALESCE(SUM(ct.SoLuong * ct.DonGiaLucDatHang), 0) AS revenue"
                + " FROM ChiTietDonHang ct"
                + " JOIN DonHang d ON d.MaDonHang = ct.MaDonHang"
                + " WHERE d.TrangThaiDonHang='HOAN_TAT'"
                + " AND d.NgayTao >= CURRENT_TIMESTAMP - INTERVAL ? DAY"
                + " AND ct.MaBienThe IN (SELECT DISTINCT MaBienTheGoiY FROM GoiYPhoiDo WHERE TrangThaiTuongTac='DA_MUA')",
            windowDays);

    var scoreDistRow =
        db.one(
            "SELECT"
                + " COALESCE(SUM(CASE WHEN DiemTongThe >= 85 THEN 1 ELSE 0 END), 0) AS recommended,"
                + " COALESCE(SUM(CASE WHEN DiemTongThe >= 70 AND DiemTongThe < 85 THEN 1 ELSE 0 END), 0) AS acceptable,"
                + " COALESCE(SUM(CASE WHEN DiemTongThe >= 50 AND DiemTongThe < 70 THEN 1 ELSE 0 END), 0) AS needsAdjustment,"
                + " COALESCE(SUM(CASE WHEN DiemTongThe < 50 THEN 1 ELSE 0 END), 0) AS notRecommended"
                + " FROM PhienThuDoAo"
                + " WHERE DiemTongThe IS NOT NULL AND ThoiGianKhoiTao >= CURRENT_TIMESTAMP - INTERVAL ? DAY",
            windowDays);

    var topCombos =
        db.rows(
            "SELECT s1.MaSanPham AS mainProductId, s2.MaSanPham AS recProductId,"
                + " MIN(p.MaBienThe) AS mainVariantId, MIN(g.MaBienTheGoiY) AS recVariantId,"
                + " s1.TenSanPham AS mainProductName, s2.TenSanPham AS recProductName,"
                + " MIN(COALESCE(b1.GiaKhuyenMai, b1.GiaNiemYet)) AS mainPrice,"
                + " MIN(COALESCE(b2.GiaKhuyenMai, b2.GiaNiemYet)) AS recPrice,"
                + " ROUND(AVG(g.DiemSauKhiPhoiKem), 0) AS avgProjectedScore,"
                + " COUNT(DISTINCT g.MaPhienThuDo) AS suggestedCount,"
                + " COUNT(DISTINCT CASE WHEN g.TrangThaiTuongTac='DA_MUA' THEN g.MaPhienThuDo END) AS purchasedCount,"
                + " (SELECT CONCAT('/api/v1/catalog/images/', h.MaHinhAnh, '/content?kind=original') FROM HinhAnhSanPham h WHERE h.MaSanPham=s1.MaSanPham ORDER BY h.LaAnhDaiDien DESC, h.ThuTuHienThi ASC LIMIT 1) AS mainImageUrl,"
                + " (SELECT CONCAT('/api/v1/catalog/images/', h.MaHinhAnh, '/content?kind=original') FROM HinhAnhSanPham h WHERE h.MaSanPham=s2.MaSanPham ORDER BY h.LaAnhDaiDien DESC, h.ThuTuHienThi ASC LIMIT 1) AS recImageUrl"
                + " FROM GoiYPhoiDo g"
                + " JOIN PhienThuDoAo p ON p.MaPhienThuDo = g.MaPhienThuDo"
                + " JOIN BienTheSanPham b1 ON b1.MaBienThe = p.MaBienThe"
                + " JOIN SanPham s1 ON s1.MaSanPham = b1.MaSanPham"
                + " JOIN BienTheSanPham b2 ON b2.MaBienThe = g.MaBienTheGoiY"
                + " JOIN SanPham s2 ON s2.MaSanPham = b2.MaSanPham"
                + " WHERE p.ThoiGianKhoiTao >= CURRENT_TIMESTAMP - INTERVAL ? DAY"
                + " GROUP BY s1.MaSanPham, s2.MaSanPham, s1.TenSanPham, s2.TenSanPham"
                + " ORDER BY purchasedCount DESC, suggestedCount DESC, avgProjectedScore DESC, s1.MaSanPham ASC, s2.MaSanPham ASC LIMIT 5",
            windowDays);

    var funnel = new ArrayList<Map<String, Object>>();
    funnel.add(Map.of("label", "Phiên thử đồ AI khởi tạo", "count", totalSessions, "note", "100% phiên trong " + windowDays + " ngày"));
    funnel.add(Map.of("label", "Render VTON thành công", "count", completedSessions, "note", pct(completedSessions, totalSessions) + "% phiên khởi tạo"));
    funnel.add(Map.of("label", "Có chấm điểm thẩm mỹ", "count", scoredSessions, "note", pct(scoredSessions, completedSessions) + "% phiên thành công"));
    funnel.add(Map.of("label", "Tương tác gợi ý phối đồ", "count", interactedCount, "note", "Thử thêm / Thêm giỏ / Đã mua"));
    funnel.add(Map.of("label", "Chốt đơn gắn phiên VTON", "count", vtonOrdersCount, "note", pct(vtonOrdersCount, completedSessions) + "% phiên hoàn tất"));

    var res = new LinkedHashMap<String, Object>();
    res.put("periodDays", windowDays);
    res.put("totalSessions", totalSessions);
    res.put("completedSessions", completedSessions);
    res.put("failedSessions", failedSessions);
    res.put("scoredSessions", scoredSessions);
    res.put("avgScore", sessionSummary.getOrDefault("avgScore", 0));
    res.put("funnel", funnel);
    res.put("interactions", interactions);
    res.put("abComparison", Map.of("vton", vtonAb, "nonVton", nonVtonAb));
    res.put(
        "crossSell",
        Map.of(
            "purchasedSuggestions", interactions.get("DA_MUA"),
            "orderLines", crossSellRow.getOrDefault("lineCount", 0),
            "revenue", crossSellRow.getOrDefault("revenue", BigDecimal.ZERO)));
    res.put("scoreDistribution", scoreDistRow);
    res.put("topCombos", topCombos);
    return res;
  }

  private static Map<String, Object> emptyAbBucket() {
    var m = new LinkedHashMap<String, Object>();
    m.put("orderCount", 0L);
    m.put("completedCount", 0L);
    m.put("returnedCount", 0L);
    m.put("returnRate", 0.0);
    m.put("revenue", BigDecimal.ZERO);
    m.put("avgOrderValue", 0L);
    return m;
  }

  private static double pct(long num, long den) {
    if (den <= 0) return 0.0;
    return Math.round(((double) num / den) * 1000.0) / 10.0;
  }

  /** Dashboard doanh thu snapshot của các đơn hoàn tất; chưa coi là báo cáo kế toán. */
  @GetMapping("/admin/reports/summary")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public Map<String, Object> report() {
    return Map.of(
        "orderCount",
        db.count("SELECT COUNT(*) FROM DonHang"),
        "completedCount",
        db.count("SELECT COUNT(*) FROM DonHang WHERE TrangThaiDonHang='HOAN_TAT'"),
        "activeProducts",
        db.count("SELECT COUNT(*) FROM SanPham WHERE TrangThaiSanPham='DANG_KINH_DOANH'"),
        "grossSales",
        db.one(
                "SELECT COALESCE(SUM(c.SoLuong*c.DonGiaLucDatHang),0) AS amount FROM ChiTietDonHang"
                    + " c JOIN DonHang d ON d.MaDonHang=c.MaDonHang WHERE"
                    + " d.TrangThaiDonHang='HOAN_TAT'")
            .get("amount"));
  }

  private Map<String, String> mapOrderSettlementStatuses() {
    Map<String, String> out = new HashMap<>();
    for (var row :
        db.rows(
            "SELECT d.MaDonHang AS orderId, q.TrangThai AS status"
                + " FROM DonHang d JOIN QuyetToanCOD q ON q.MaQuyetToan = d.MaQuyetToan"
                + " WHERE q.TrangThai IN ('CHO_THU_NGAN_XAC_NHAN', 'DA_QUYET_TOAN')")) {
      out.put(Db.text(row, "orderId"), Db.text(row, "status"));
    }
    return out;
  }

  @SuppressWarnings("unchecked")
  private Map<String, Object> decorateSettlement(Map<String, Object> raw) {
    var m = new LinkedHashMap<>(raw);
    List<String> orderIds = List.of();
    Object rawIds = m.remove("orderIdsJson");
    if (rawIds instanceof List<?> list) {
      orderIds = list.stream().map(String::valueOf).toList();
    } else if (rawIds != null && !rawIds.toString().isBlank()) {
      try {
        orderIds = ((List<?>) json.readValue(rawIds.toString(), List.class))
            .stream().map(String::valueOf).toList();
      } catch (Exception ignored) {}
    } else if (m.get("orderIds") instanceof List<?> list) {
      orderIds = list.stream().map(String::valueOf).toList();
    }
    m.put("orderIds", orderIds);
    m.put("orderCount", orderIds.size());
    if (m.get("createdAt") != null) m.put("createdAt", m.get("createdAt").toString());

    String status = Db.text(m, "status");
    Object handlerId = m.remove("handlerId");
    Object handlerName = m.remove("handlerName");
    Object handledAt = m.remove("handledAt");
    if ("DA_QUYET_TOAN".equals(status)) {
      m.put("confirmedBy", handlerId);
      m.put("confirmedByName", handlerName);
      m.put("confirmedAt", handledAt == null ? null : handledAt.toString());
    } else if ("TU_CHOI".equals(status)) {
      m.put("rejectedBy", handlerId);
      m.put("rejectedByName", handlerName);
      m.put("rejectedAt", handledAt == null ? null : handledAt.toString());
    }

    String id = Db.text(m, "id");
    long amt = Db.money(m, "amount").setScale(0, java.math.RoundingMode.HALF_UP).longValue();
    String addInfo = java.net.URLEncoder.encode("YFS QT " + id, java.nio.charset.StandardCharsets.UTF_8);
    m.put(
        "vietQrUrl",
        "https://img.vietqr.io/image/TCB-19038917693011-compact2.png?amount="
            + Math.max(0, amt)
            + "&addInfo="
            + addInfo
            + "&accountName=NGUYEN%20VU%20KHANH");
    m.put("bankName", "Techcombank");
    m.put("accountNumber", "19038917693011");
    m.put("accountName", "NGUYEN VU KHANH");
    m.put("transferContent", "YFS QT " + id);
    return m;
  }

  private Map<String, Object> buildShipperSettlementSummary(String shipperId) {
    var unsettledOrders =
        db.rows(
            "SELECT MaDonHang AS orderId, TenNguoiNhan AS recipientName, SoDienThoaiNhan AS phone, "
                + "DiaChiGiaoChiTiet AS address, SoTienThuHo AS collectAmount, NgayCapNhat AS deliveredAt "
                + "FROM DonHang "
                + "WHERE MaNguoiGiaoHang=? AND KenhBanHang='ONLINE_APP' AND TrangThaiDonHang='HOAN_TAT' "
                + "AND PhuongThucThanhToan='COD_TIEN_MAT_KHI_NHAN' AND SoTienThuHo > 0 AND MaQuyetToan IS NULL "
                + "ORDER BY NgayCapNhat DESC",
            shipperId);
    var doorVietQrList =
        db.rows(
            "SELECT MaDonHang AS orderId, TenNguoiNhan AS recipientName, SoDienThoaiNhan AS phone, "
                + "DiaChiGiaoChiTiet AS address, SoTienThuHo AS collectAmount, NgayCapNhat AS deliveredAt "
                + "FROM DonHang "
                + "WHERE MaNguoiGiaoHang=? AND KenhBanHang='ONLINE_APP' AND TrangThaiDonHang='HOAN_TAT' "
                + "AND PhuongThucThanhToan='COD_VIETQR_KHI_NHAN' AND SoTienThuHo > 0 "
                + "ORDER BY NgayCapNhat DESC",
            shipperId);

    BigDecimal unsettledAmount = BigDecimal.ZERO;
    for (var o : unsettledOrders) unsettledAmount = unsettledAmount.add(Db.money(o, "collectAmount"));
    BigDecimal doorVietQrAmount = BigDecimal.ZERO;
    for (var o : doorVietQrList) doorVietQrAmount = doorVietQrAmount.add(Db.money(o, "collectAmount"));

    var mySettlements =
        db.rows(
                SETTLEMENT_SELECT + " WHERE q.MaNhanVienGiaoVan=? ORDER BY q.ThoiGianTao DESC, q.MaQuyetToan DESC",
                shipperId)
            .stream()
            .map(this::decorateSettlement)
            .toList();

    var returnParcels =
        db.rows(
            "SELECT d.MaDonHang AS orderId, d.TenNguoiNhan AS recipientName, d.DiaChiGiaoChiTiet AS address, "
                + "d.GhiChuDonHang AS reason, d.NgayCapNhat AS updatedAt, "
                + "(NOT EXISTS (SELECT 1 FROM BienDongKho b WHERE b.MaThamChieu=d.MaDonHang "
                + "AND (b.LoaiBienDong='NHAP_KHO_HANG_HOAN' OR b.GhiChu='Hàng hoàn lỗi - chuyển kho chờ thanh lý') "
                + "AND COALESCE(b.GhiChu,'') <> 'Hủy giữ tồn')) AS returnPending "
                + "FROM DonHang d WHERE d.MaNguoiGiaoHang=? AND d.TrangThaiDonHang='TRA_HANG' "
                + "ORDER BY d.NgayCapNhat DESC LIMIT 30",
            shipperId);

    long previewAmt = unsettledAmount.setScale(0, java.math.RoundingMode.HALF_UP).longValue();
    String previewInfo = "YFS COD " + shipperId;
    String previewQrUrl =
        "https://img.vietqr.io/image/TCB-19038917693011-compact2.png?amount="
            + Math.max(0, previewAmt)
            + "&addInfo="
            + java.net.URLEncoder.encode(previewInfo, java.nio.charset.StandardCharsets.UTF_8)
            + "&accountName=NGUYEN%20VU%20KHANH";

    var res = new LinkedHashMap<String, Object>();
    res.put("shipperId", shipperId);
    res.put("unsettledOrders", unsettledOrders);
    res.put("unsettledAmount", unsettledAmount);
    res.put("doorVietQrOrders", doorVietQrList);
    res.put("doorVietQrAmount", doorVietQrAmount);
    res.put("settlements", mySettlements);
    res.put("returnParcels", returnParcels);
    res.put(
        "bankInfo",
        Map.of(
            "bankName", "Techcombank",
            "accountNumber", "19038917693011",
            "accountName", "NGUYEN VU KHANH",
            "transferContent", previewInfo,
            "vietQrUrl", previewQrUrl));
    return res;
  }

  private List<Map<String, Object>> fetchShiftCashMovements(String shiftId) {
    return db.rows(
        "SELECT p.MaPhieuThuChi AS id, p.MaCaLamViec AS shiftId, p.LoaiPhieu AS type, p.HangMuc AS category,"
            + " p.SoTien AS amount, p.MaDonHangLienQuan AS orderId, p.LyDo AS reason,"
            + " p.MaNguoiTao AS createdBy, COALESCE(u.HoVaTen, p.MaNguoiTao, '') AS createdByName,"
            + " p.ThoiGianTao AS createdAt"
            + " FROM PhieuThuChiCa p LEFT JOIN NguoiDung u ON u.MaNguoiDung=p.MaNguoiTao"
            + " WHERE p.MaCaLamViec=? ORDER BY p.ThoiGianTao DESC",
        shiftId);
  }

  private void populateShiftFinancials(Map<String, Object> row) {
    String sid = Db.text(row, "shiftId");
    // Ưu tiên khớp chính xác DonHang.MaCaLamViec = c.MaCaLamViec; fallback mốc thời gian cho đơn lịch sử chưa gắn MaCaLamViec.
    String shiftMatchClause =
        " (d.MaCaLamViec = ? OR (d.MaCaLamViec IS NULL"
            + " AND d.MaThuNgan = (SELECT MaThuNgan FROM CaLamViecThuNgan WHERE MaCaLamViec = ?)"
            + " AND d.NgayTao >= (SELECT ThoiGianMoCa FROM CaLamViecThuNgan WHERE MaCaLamViec = ?)"
            + " AND d.NgayTao < COALESCE((SELECT ThoiGianDongCa FROM CaLamViecThuNgan WHERE MaCaLamViec = ?), CURRENT_TIMESTAMP(6))))";
    // Không làm lệch hồi tố ca cũ khi trả hàng xuyên ca: đơn TRA_HANG có phiếu CHI HOAN_TIEN_TRA_HANG vẫn giữ nguyên cashSales ca bán,
    // còn ca thực hiện rút tiền mặt trả khách sẽ trừ đúng vào cashRefunds.
    String cashOrderEligible =
        " (d.TrangThaiDonHang = 'HOAN_TAT' OR (d.TrangThaiDonHang = 'TRA_HANG'"
            + " AND EXISTS (SELECT 1 FROM PhieuThuChiCa pt WHERE pt.MaDonHangLienQuan = d.MaDonHang AND pt.HangMuc = 'HOAN_TIEN_TRA_HANG')))";
    var cashGross =
        db.one(
            "SELECT COALESCE(SUM(ct.SoLuong * ct.DonGiaLucDatHang), 0) AS gross"
                + " FROM ChiTietDonHang ct JOIN DonHang d ON d.MaDonHang = ct.MaDonHang"
                + " WHERE" + shiftMatchClause
                + " AND d.KenhBanHang = 'TAI_QUAY_POS' AND d.PhuongThucThanhToan = 'TIEN_MAT_TAI_QUAY'"
                + " AND" + cashOrderEligible,
            sid, sid, sid, sid);
    BigDecimal cashDiscounts =
        Db.money(
            db.one(
                "SELECT COALESCE(SUM(TienGiamGia), 0) AS amount FROM DonHang d"
                    + " WHERE" + shiftMatchClause
                    + " AND d.KenhBanHang = 'TAI_QUAY_POS' AND d.PhuongThucThanhToan = 'TIEN_MAT_TAI_QUAY'"
                    + " AND" + cashOrderEligible,
                sid, sid, sid, sid),
            "amount");
    var qrGross =
        db.one(
            "SELECT COALESCE(SUM(ct.SoLuong * ct.DonGiaLucDatHang), 0) AS gross"
                + " FROM ChiTietDonHang ct JOIN DonHang d ON d.MaDonHang = ct.MaDonHang"
                + " WHERE" + shiftMatchClause
                + " AND d.KenhBanHang = 'TAI_QUAY_POS' AND d.PhuongThucThanhToan = 'VIETQR_TAI_QUAY'"
                + " AND d.TrangThaiDonHang = 'HOAN_TAT'",
            sid, sid, sid, sid);
    BigDecimal qrDiscounts =
        Db.money(
            db.one(
                "SELECT COALESCE(SUM(TienGiamGia), 0) AS amount FROM DonHang d"
                    + " WHERE" + shiftMatchClause
                    + " AND d.KenhBanHang = 'TAI_QUAY_POS' AND d.PhuongThucThanhToan = 'VIETQR_TAI_QUAY'"
                    + " AND d.TrangThaiDonHang = 'HOAN_TAT'",
                sid, sid, sid, sid),
            "amount");

    var codRows =
        db.rows(
            "SELECT COALESCE(SUM(TongTienNop), 0) AS total, COUNT(*) AS cnt"
                + " FROM QuyetToanCOD"
                + " WHERE MaCaLamViec=? AND TrangThai='DA_QUYET_TOAN' AND PhuongThucNop='TIEN_MAT'",
            sid);
    BigDecimal codCashIn = codRows.isEmpty() ? BigDecimal.ZERO : Db.money(codRows.getFirst(), "total");
    int codSettlementCount =
        codRows.isEmpty() ? 0 : ((Number) codRows.getFirst().getOrDefault("cnt", 0)).intValue();

    List<Map<String, Object>> cashMovements = fetchShiftCashMovements(sid);
    BigDecimal otherCashIn = BigDecimal.ZERO;
    BigDecimal cashRefunds = BigDecimal.ZERO;
    BigDecimal otherCashOut = BigDecimal.ZERO;
    for (var m : cashMovements) {
      BigDecimal amt = Db.money(m, "amount");
      String t = Db.text(m, "type");
      String cat = Db.text(m, "category");
      if ("THU".equals(t)) {
        otherCashIn = otherCashIn.add(amt);
      } else if ("HOAN_TIEN_TRA_HANG".equals(cat)) {
        cashRefunds = cashRefunds.add(amt);
      } else {
        otherCashOut = otherCashOut.add(amt);
      }
    }

    var editedOrders =
        db.rows(
            "SELECT d.MaDonHang AS orderId, d.TenNguoiNhan AS recipientName, d.PhuongThucThanhToan AS paymentMethod,"
                + " d.GhiChuDonHang AS orderNote, d.NgayCapNhat AS updatedAt,"
                + " GREATEST(0, COALESCE((SELECT SUM(c.SoLuong * c.DonGiaLucDatHang) FROM ChiTietDonHang c WHERE c.MaDonHang=d.MaDonHang), 0) - d.TienGiamGia) AS total"
                + " FROM DonHang d WHERE" + shiftMatchClause
                + " AND d.KenhBanHang='TAI_QUAY_POS' AND d.GhiChuDonHang LIKE '%Sửa đơn POS%'"
                + " ORDER BY d.NgayCapNhat DESC",
            sid, sid, sid, sid);

    BigDecimal cashSales = Db.money(cashGross, "gross").subtract(cashDiscounts).max(BigDecimal.ZERO);
    BigDecimal vietQrSales = Db.money(qrGross, "gross").subtract(qrDiscounts).max(BigDecimal.ZERO);
    BigDecimal expectedCash =
        Db.money(row, "openingCash")
            .add(cashSales)
            .add(codCashIn)
            .add(otherCashIn)
            .subtract(cashRefunds)
            .subtract(otherCashOut);
    row.put("cashSales", cashSales);
    row.put("vietQrSales", vietQrSales);
    row.put("codCashIn", codCashIn);
    row.put("codSettlementCount", codSettlementCount);
    row.put("otherCashIn", otherCashIn);
    row.put("cashRefunds", cashRefunds);
    row.put("otherCashOut", otherCashOut);
    row.put("cashMovements", cashMovements);
    row.put("editedPaymentOrders", editedOrders);
    row.put("expectedCash", expectedCash);
  }

  private List<Map<String, Object>> syncAndListDamagedItems() {
    var historical =
        db.rows(
            "SELECT b.MaThamChieu AS orderId, b.MaBienThe AS variantId, "
                + "COALESCE((SELECT c.SoLuong FROM ChiTietDonHang c WHERE c.MaDonHang=b.MaThamChieu AND c.MaBienThe=b.MaBienThe LIMIT 1), 1) AS quantity, "
                + "b.MaNhanVienThucHien AS recordedBy, b.GhiChu AS note "
                + "FROM BienDongKho b "
                + "WHERE b.GhiChu='Hàng hoàn lỗi - chuyển kho chờ thanh lý' AND b.MaThamChieu IS NOT NULL "
                + "AND NOT EXISTS (SELECT 1 FROM KhoHangLoi k WHERE k.MaDonHang=b.MaThamChieu AND k.MaBienThe=b.MaBienThe) "
                + "ORDER BY b.NgayThucHien DESC");
    for (var h : historical) {
      String orderId = Db.text(h, "orderId");
      String variantId = Db.text(h, "variantId");
      if (orderId.isBlank() || variantId.isBlank()) continue;
      int qty = Math.max(1, ((Number) h.getOrDefault("quantity", 1)).intValue());
      db.exec(
          "INSERT IGNORE INTO KhoHangLoi(MaHangLoi,MaDonHang,MaBienThe,SoLuong,TrangThaiXuLy,GhiChu,MaNguoiGhiNhan)"
              + " VALUES(?,?,?,?,'CHO_XU_LY_LOI',?,?)",
          db.nextId("HL"),
          orderId,
          variantId,
          qty,
          Db.text(h, "note"),
          Db.text(h, "recordedBy").isBlank() ? null : Db.text(h, "recordedBy"));
    }
    return db.rows(
        DAMAGED_SELECT
            + " ORDER BY CASE WHEN k.TrangThaiXuLy='CHO_XU_LY_LOI' THEN 0 ELSE 1 END,"
            + " k.ThoiGianGhiNhan DESC, k.MaHangLoi DESC");
  }

  /** Đọc quyền từ Authentication đã được nạp lại từ DB. */
  private static boolean has(Authentication a, String role) {
    return a.getAuthorities().stream().anyMatch(x -> x.getAuthority().equals("ROLE_" + role));
  }
}
