package com.yofaso.shop.auth;

import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Idempotency;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.order.OrderService;

/** Tài khoản thật trong MySQL, BCrypt, access JWT 15 phút và refresh xoay vòng. */
@Service
public class AuthService {
  private final Db db;
  private final PasswordEncoder passwords;
  private final JwtEncoder encoder;
  private final String catalogBase;
  private final com.yofaso.shop.notification.NotificationService notifications;

  /** Nhận các thành phần mã hóa và dịch vụ thông báo do Spring cung cấp. */
  public AuthService(
      Db db,
      PasswordEncoder passwords,
      JwtEncoder encoder,
      com.yofaso.shop.notification.NotificationService notifications,
      @org.springframework.beans.factory.annotation.Value("${app.catalog.public-base-url:}") String catalogBase) {
    this.db = db;
    this.passwords = passwords;
    this.encoder = encoder;
    this.notifications = notifications;
    this.catalogBase = catalogBase == null ? "" : catalogBase.replaceAll("/+$", "");
  }

  /** Chuẩn hóa SĐT Việt Nam (+84 / 84 -> 0) để đối chiếu chính xác khách vãng lai. */
  public static String normalizeVnPhone(String raw) {
    if (raw == null) return "";
    String clean = raw.trim().replaceAll("[\\s.\\-()]+", "");
    if (clean.startsWith("+84") && clean.length() >= 11) {
      return "0" + clean.substring(3);
    }
    if (clean.startsWith("84") && clean.length() == 11) {
      return "0" + clean.substring(2);
    }
    return clean;
  }

  /** Kiểm tra tài khoản có phải là khách vãng lai thuần (chỉ mang duy nhất ROLE_WALK_IN_CUSTOMER). */
  public static boolean isWalkInOnly(List<String> roles) {
    return roles != null
        && !roles.isEmpty()
        && roles.stream().allMatch("ROLE_WALK_IN_CUSTOMER"::equals);
  }

  /** Đăng ký luôn là CUSTOMER; nếu SĐT thuộc khách vãng lai VT006 thì nâng cấp tại chỗ giữ nguyên điểm & lịch sử đơn. */
  @Transactional
  public Map<String, Object> register(AuthController.Register body) {
    validatePassword(body.password());
    if (body.fullName() != null && !body.fullName().isBlank()) {
      Problem.require(
          body.fullName().trim().matches("^[\\p{L}\\s]+$"),
          422,
          "FULL_NAME_INVALID",
          "Họ và tên không được chứa số hoặc ký tự đặc biệt.");
    }
    String email = AccountEmail.reserve(db, body.email(), "");
    String rawPhone = body.phone().trim();
    String normPhone = normalizeVnPhone(rawPhone);
    String fullName =
        body.fullName() == null || body.fullName().isBlank()
            ? body.username()
            : body.fullName().trim();
    String gender =
        (body.gender() != null
                && Set.of("NAM", "NU", "KHAC").contains(body.gender().toUpperCase(Locale.ROOT)))
            ? body.gender().toUpperCase(Locale.ROOT)
            : "NU";

    var existingByPhone =
        db.rows(
            "SELECT MaNguoiDung FROM NguoiDung WHERE SoDienThoai=? OR SoDienThoai=? FOR UPDATE",
            rawPhone,
            normPhone);
    if (!existingByPhone.isEmpty()) {
      String existingId = Db.text(existingByPhone.getFirst(), "MaNguoiDung");
      if (isWalkInOnly(roles(existingId))) {
        Problem.require(
            db.count(
                    "SELECT COUNT(*) FROM NguoiDung WHERE TenDangNhap=? AND MaNguoiDung<>?",
                    body.username(),
                    existingId)
                == 0,
            409,
            "USERNAME_IN_USE",
            "Tên đăng nhập đã tồn tại.");
        db.exec(
            "UPDATE NguoiDung SET TenDangNhap=?,MatKhau=?,HoVaTen=?,SoDienThoai=?,Email=?,"
                + "NgaySinh=?,GioiTinh=?,TrangThaiHoatDong='HOAT_DONG' WHERE MaNguoiDung=?",
            body.username(),
            passwords.encode(body.password()),
            fullName,
            rawPhone,
            email,
            body.dateOfBirth(),
            gender,
            existingId);
        db.exec(
            "DELETE FROM NguoiDung_VaiTro WHERE MaNguoiDung=? AND MaVaiTro="
                + "(SELECT MaVaiTro FROM VaiTro WHERE TenVaiTro='ROLE_WALK_IN_CUSTOMER')",
            existingId);
        Problem.require(
            db.exec(
                    "INSERT INTO NguoiDung_VaiTro(MaNguoiDung,MaVaiTro)"
                        + " SELECT ?,MaVaiTro FROM VaiTro WHERE TenVaiTro='ROLE_CUSTOMER'",
                    existingId)
                == 1,
            503,
            "ROLE_CONFIG_INVALID",
            "Hệ thống chưa thiết lập vai trò khách hàng chuẩn.");
        db.bumpAuthVersion(existingId);
        grantWelcomeVouchers(existingId);
        checkAndGrantBirthdayVoucher(existingId);
        db.audit(existingId, "WALK_IN_UPGRADED_REGISTER", rawPhone);
        return tokens(existingId);
      }
      throw new Problem(
          409, "PHONE_IN_USE", "Số điện thoại này đã được sử dụng bởi tài khoản khác.");
    }

    String id = db.nextId("ND");
    db.exec(
        "INSERT INTO NguoiDung(MaNguoiDung,TenDangNhap,MatKhau,HoVaTen,SoDienThoai,Email,NgaySinh,GioiTinh)"
            + " VALUES(?,?,?,?,?,?,?,?)",
        id,
        body.username(),
        passwords.encode(body.password()),
        fullName,
        rawPhone,
        email,
        body.dateOfBirth(),
        gender);
    Problem.require(
        db.exec(
                "INSERT INTO NguoiDung_VaiTro(MaNguoiDung,MaVaiTro)"
                    + " SELECT ?,MaVaiTro FROM VaiTro WHERE TenVaiTro='ROLE_CUSTOMER'",
                id)
            == 1,
        503,
        "ROLE_CONFIG_INVALID",
        "Hệ thống chưa thiết lập vai trò khách hàng chuẩn.");
    grantWelcomeVouchers(id);
    checkAndGrantBirthdayVoucher(id);
    return tokens(id);
  }

  /**
   * Khi tài khoản chính (OAuth/khách đã đăng nhập) gắn SĐT trùng với khách vãng lai VT006,
   * hợp nhất toàn bộ điểm tích lũy, lịch sử điểm, đơn hàng và phiên thử đồ sang tài khoản chính rồi xóa stub VT006.
   * Trả true nếu SĐT đã sẵn sàng gán cho targetUserId; ném 409 nếu trùng tài khoản khác và throwOnConflict=true.
   */
  public boolean mergeWalkInStubForPhone(String targetUserId, String rawPhone, boolean throwOnConflict) {
    if (rawPhone == null || rawPhone.isBlank()) return true;
    String clean = rawPhone.trim();
    String norm = normalizeVnPhone(clean);
    var others =
        db.rows(
            "SELECT MaNguoiDung, DiemTichLuy, HangThanhVien FROM NguoiDung"
                + " WHERE (SoDienThoai=? OR SoDienThoai=?) AND MaNguoiDung<>? FOR UPDATE",
            clean,
            norm,
            targetUserId);
    if (others.isEmpty()) return true;

    var other = others.getFirst();
    String stubId = Db.text(other, "MaNguoiDung");
    if (!isWalkInOnly(roles(stubId))) {
      if (throwOnConflict) {
        throw new Problem(
            409, "PHONE_IN_USE", "Số điện thoại này đã được sử dụng bởi tài khoản khác.");
      }
      return false;
    }

    var target =
        db.one(
            "SELECT DiemTichLuy, HangThanhVien FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE",
            targetUserId);
    int targetPoints = ((Number) target.getOrDefault("DiemTichLuy", 0)).intValue();
    int stubPoints = ((Number) other.getOrDefault("DiemTichLuy", 0)).intValue();
    String targetTier = Db.text(target, "HangThanhVien");
    String stubTier = Db.text(other, "HangThanhVien");

    db.exec("UPDATE DonHang SET MaNguoiDung=? WHERE MaNguoiDung=?", targetUserId, stubId);
    db.exec("UPDATE LichSuDiemThuong SET MaNguoiDung=? WHERE MaNguoiDung=?", targetUserId, stubId);
    db.exec("UPDATE PhienThuDoAo SET MaNguoiDung=? WHERE MaNguoiDung=?", targetUserId, stubId);
    db.exec("UPDATE TacVuAI SET MaNguoiDung=? WHERE MaNguoiDung=?", targetUserId, stubId);
    db.exec("DELETE FROM NguoiDung_KhuyenMai WHERE MaNguoiDung=?", stubId);
    db.exec("DELETE FROM NguoiDung_VaiTro WHERE MaNguoiDung=?", stubId);
    db.exec("DELETE FROM ThongBao WHERE MaNguoiDung=?", stubId);
    db.exec("DELETE FROM ThietBiThongBao WHERE MaNguoiDung=?", stubId);
    db.exec("DELETE FROM SoDiaChi WHERE MaNguoiDung=?", stubId);
    db.exec("DELETE FROM GioHang WHERE MaNguoiDung=?", stubId);
    db.exec("DELETE FROM NguoiDung WHERE MaNguoiDung=?", stubId);

    int mergedPoints = Math.max(0, targetPoints + stubPoints);
    int tierPts = OrderService.computeTierPoints(db, targetUserId, mergedPoints);
    String baseTier = OrderService.tierForPoints(0, targetTier);
    String highestExisting =
        OrderService.tierForPoints(0, stubTier).equals(OrderService.tierForPoints(0, baseTier))
            ? baseTier
            : OrderService.higherTier(targetTier, stubTier);
    String nextTier = OrderService.tierForPoints(tierPts, highestExisting);
    db.exec(
        "UPDATE NguoiDung SET DiemTichLuy=?, HangThanhVien=? WHERE MaNguoiDung=?",
        mergedPoints,
        nextTier,
        targetUserId);
    db.audit(targetUserId, "WALK_IN_MERGED_OAUTH", stubId + ":" + clean);
    return true;
  }

  /** Xác thực mà không tiết lộ tên đăng nhập có tồn tại hay không; chấp nhận tên đăng nhập, email hoặc SĐT; chặn VT006. */
  @Transactional
  public Map<String, Object> login(String username, String password) {
    Problem.require(
        password.getBytes(java.nio.charset.StandardCharsets.UTF_8).length <= 72,
        401,
        "LOGIN_FAILED",
        "Tên đăng nhập hoặc mật khẩu không đúng.");
    String input = username.trim();
    var users = db.rows(
        "SELECT * FROM NguoiDung WHERE TenDangNhap=? OR LOWER(TRIM(Email))=? OR SoDienThoai=?",
        input, input.toLowerCase(Locale.ROOT), input);
    // Hash giả đảm bảo nhánh tài khoản không tồn tại vẫn thực hiện BCrypt.
    String hash =
        users.isEmpty()
            ? "$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW"
            : Db.text(users.getFirst(), "MatKhau");
    boolean match = passwords.matches(password, hash);
    Problem.require(
        !users.isEmpty() && match && "HOAT_DONG".equals(users.getFirst().get("TrangThaiHoatDong")),
        401,
        "LOGIN_FAILED",
        "Tên đăng nhập hoặc mật khẩu không đúng.");
    String userId = Db.text(users.getFirst(), "MaNguoiDung");
    Problem.require(
        !isWalkInOnly(roles(userId)),
        403,
        "WALK_IN_LOGIN_FORBIDDEN",
        "Tài khoản khách vãng lai chưa kích hoạt đăng nhập. Vui lòng đăng ký bằng chính số điện thoại này để giữ nguyên điểm tích lũy.");
    return tokens(userId);
  }

  /** Refresh chỉ dùng một lần; đọc và xóa nguyên tử qua EphemeralStore (Redis/RAM). */
  @Transactional
  public synchronized Map<String, Object> refresh(String token) {
    String tokenHash = Idempotency.hash(token);
    Map<String, Object> row = db.ephemeral().consume("refresh", tokenHash);
    Problem.require(row != null, 401, "REFRESH_INVALID", "Refresh token không hợp lệ.");
    Problem.require(
        ((Number) row.get("ExpiresAt")).longValue() > System.currentTimeMillis(),
        401,
        "REFRESH_INVALID",
        "Refresh token đã hết hạn.");
    String id = Db.text(row, "MaNguoiDung");
    var user =
        db.one(
            "SELECT TrangThaiHoatDong,MatKhau,PhienBanXacThuc FROM NguoiDung WHERE MaNguoiDung=?",
            id);
    Problem.require(
        "HOAT_DONG".equals(user.get("TrangThaiHoatDong")),
        401,
        "ACCOUNT_LOCKED",
        "Tài khoản đang khóa.");
    long currentVersion =
        user.get("PhienBanXacThuc") instanceof Number n ? n.longValue() : db.authVersion(id);
    Problem.require(
        Objects.equals(row.get("credentialStamp"), Idempotency.hash(Db.text(user, "MatKhau")))
            && ((Number) row.get("authVersion")).longValue() == currentVersion,
        401,
        "REFRESH_INVALID",
        "Thông tin xác thực đã thay đổi.");
    return tokens(id);
  }

  /** Logout thu hồi refresh được cấp cho đúng người dùng hiện tại. */
  public void logout(String id, String token) {
    String tokenHash = Idempotency.hash(token);
    var row = db.ephemeral().get("refresh", tokenHash);
    if (row != null && id.equals(row.get("MaNguoiDung"))) {
      db.ephemeral().remove("refresh", tokenHash);
    }
  }

  /** Chỉ trả hồ sơ an toàn, không có password hash hay PhienBanXacThuc; bổ sung tierPoints xét hạng trọn đời. */
  public Map<String, Object> me(String id) {
    checkAndGrantBirthdayVoucher(id);
    var user =
        db.one(
            "SELECT MaNguoiDung AS userId,TenDangNhap AS username,HoVaTen AS fullName,SoDienThoai"
                + " AS phone,Email AS email,NgaySinh AS dateOfBirth,GioiTinh AS gender,DiemTichLuy AS loyaltyPoints,HangThanhVien AS"
                + " membership,AnhDaiDien AS avatarKey FROM NguoiDung WHERE MaNguoiDung=?",
            id);
    int walletPoints = ((Number) user.getOrDefault("loyaltyPoints", 0)).intValue();
    user.put("tierPoints", OrderService.computeTierPoints(db, id, walletPoints));
    user.put("roles", roles(id));
    user.put(
        "linkedProviders",
        db.rows("SELECT NhaCungCap FROM LienKetDangNhap WHERE MaNguoiDung=? ORDER BY NgayLienKet", id)
            .stream()
            .map(r -> Db.text(r, "NhaCungCap"))
            .toList());
    String avatarKey = Db.text(user, "avatarKey");
    if (!avatarKey.isEmpty()) {
      user.put("avatarUrl", "/api/v1/users/" + id + "/avatar?v=" + Idempotency.hash(avatarKey).substring(0, 8));
      // Avatars được chuyển sang yofasoshop-private (không trỏ trực tiếp public CDN URL)
      user.put("avatarDirectUrl", null);
    } else {
      user.put("avatarUrl", null);
      user.put("avatarDirectUrl", null);
    }
    return user;
  }

  /** Lấy role hiện hành từ quan hệ n-n ERD. */
  public List<String> roles(String id) {
    return db
        .rows(
            "SELECT v.TenVaiTro FROM VaiTro v JOIN NguoiDung_VaiTro r ON r.MaVaiTro=v.MaVaiTro"
                + " WHERE r.MaNguoiDung=?",
            id)
        .stream()
        .map(r -> Db.text(r, "TenVaiTro"))
        .toList();
  }

  /** Xác nhận mật khẩu hiện tại trước thao tác nhạy cảm đổi email. */
  public void confirmPassword(String id,String input) {
    Problem.require(input!=null && input.getBytes(java.nio.charset.StandardCharsets.UTF_8).length<=72,
      400,"PASSWORD_CONFIRMATION_REQUIRED","Đổi email cần currentPassword đúng.");
    var user=db.one("SELECT MatKhau FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE",id);
    Problem.require(passwords.matches(input,Db.text(user,"MatKhau")),400,"PASSWORD_CONFIRMATION_REQUIRED","Đổi email cần currentPassword đúng.");
  }

  /** Đổi mật khẩu, thu hồi mọi refresh và làm access token cũ vô hiệu. */
  @Transactional
  public void changePassword(String id, String oldPassword, String next) {
    validatePassword(next);
    Problem.require(
        oldPassword.getBytes(java.nio.charset.StandardCharsets.UTF_8).length <= 72,
        400,
        "PASSWORD_MISMATCH",
        "Mật khẩu hiện tại không đúng.");
    var user = db.one("SELECT MatKhau FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE", id);
    Problem.require(
        passwords.matches(oldPassword, Db.text(user, "MatKhau")),
        400,
        "PASSWORD_MISMATCH",
        "Mật khẩu hiện tại không đúng.");
    db.exec(
        "UPDATE NguoiDung SET MatKhau=? WHERE MaNguoiDung=?",
        passwords.encode(next),
        id);
    db.bumpAuthVersion(id);
  }

  /** Cấp cặp JWT + refresh token cho các luồng xác thực nội bộ (đăng nhập thường & OAuth2). */
  Map<String, Object> issueTokens(String id) {
    return tokens(id);
  }

  /** Cấp access và refresh; refresh lưu SHA256 trong EphemeralStore (TTL 7 ngày). */
  private Map<String, Object> tokens(String id) {
    var now = Instant.now();
    var user = db.one("SELECT MatKhau,PhienBanXacThuc FROM NguoiDung WHERE MaNguoiDung=?", id);
    long authVer =
        user.get("PhienBanXacThuc") instanceof Number n ? n.longValue() : db.authVersion(id);
    String credStamp = Idempotency.hash(Db.text(user, "MatKhau"));
    var claims =
        JwtClaimsSet.builder()
            .issuer("yofasoshop")
            .audience(List.of("yofasoshop-api"))
            .subject(id)
            .issuedAt(now)
            .expiresAt(now.plusSeconds(900))
            .claim("authVersion", authVer)
            .claim("credentialStamp", credStamp)
            .claim("roles", roles(id))
            .build();
    String access =
        encoder
            .encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
            .getTokenValue();
    byte[] random = new byte[48];
    new SecureRandom().nextBytes(random);
    String refresh = Base64.getUrlEncoder().withoutPadding().encodeToString(random);
    String tokenHash = Idempotency.hash(refresh);
    db.ephemeral()
        .putUserToken(
            id,
            tokenHash,
            Db.row(
                "TokenHash", tokenHash,
                "MaNguoiDung", id,
                "ExpiresAt", now.plusSeconds(7L * 86400).toEpochMilli(),
                "authVersion", authVer,
                "credentialStamp", credStamp),
            Duration.ofDays(7));
    return Map.of(
        "accessToken",
        access,
        "refreshToken",
        refresh,
        "tokenType",
        "Bearer",
        "expiresIn",
        900,
        "user",
        me(id));
  }

  /** Tự động tặng 2 voucher chào mừng (VTON5, FREESHIP) cho tài khoản mới đăng ký. */
  public void grantWelcomeVouchers(String userId) {
    try {
      int granted = db.exec(
          "INSERT IGNORE INTO NguoiDung_KhuyenMai (MaNguoiDung, MaKhuyenMai, NgayThuThap, TrangThai) "
              + "SELECT ?, MaKhuyenMai, CURRENT_TIMESTAMP, 'CHUA_DUNG' FROM KhuyenMai "
              + "WHERE MaPhieuGiamGia IN ('VTON5', 'FREESHIP') AND TrangThai='DANG_DIEN_RA'",
          userId);
      if (granted > 0 && notifications != null) {
        notifications.notifyUser(
            userId,
            "Chào mừng đến YoFaSo Atelier!",
            "Tặng bạn bộ voucher chào mừng VTON5 & FREESHIP trong ví ưu đãi. Hãy khám phá và ướm thử đồ AI ngay hôm nay!",
            "KHUYEN_MAI",
            "/promotions");
      }
    } catch (Exception ignored) {
      // Không chặn luồng đăng ký nếu bảng khuyến mãi chưa sẵn sàng
    }
  }

  /** Tự động kiểm tra và tặng voucher BIRTHDAY15 trong cả tháng sinh nhật cho khách hàng ROLE_CUSTOMER (1 lần/năm, an toàn năm thứ 2+). */
  public void checkAndGrantBirthdayVoucher(String userId) {
    try {
      int granted = db.exec(
          "INSERT INTO NguoiDung_KhuyenMai (MaNguoiDung, MaKhuyenMai, NgayThuThap, TrangThai) "
              + "SELECT u.MaNguoiDung, km.MaKhuyenMai, CURRENT_TIMESTAMP, 'CHUA_DUNG' "
              + "FROM NguoiDung u "
              + "CROSS JOIN KhuyenMai km "
              + "WHERE u.MaNguoiDung = ? "
              + "  AND km.MaPhieuGiamGia = 'BIRTHDAY15' "
              + "  AND km.TrangThai = 'DANG_DIEN_RA' "
              + "  AND u.NgaySinh IS NOT NULL "
              + "  AND MONTH(u.NgaySinh) = MONTH(CURRENT_DATE) "
              + "  AND u.TrangThaiHoatDong = 'HOAT_DONG' "
              + "  AND EXISTS ("
              + "      SELECT 1 FROM NguoiDung_VaiTro nv "
              + "      JOIN VaiTro vt ON vt.MaVaiTro = nv.MaVaiTro "
              + "      WHERE nv.MaNguoiDung = u.MaNguoiDung AND vt.TenVaiTro = 'ROLE_CUSTOMER'"
              + "  ) "
              + "  AND NOT EXISTS ("
              + "      SELECT 1 FROM NguoiDung_KhuyenMai ndkm "
              + "      WHERE ndkm.MaNguoiDung = u.MaNguoiDung "
              + "        AND ndkm.MaKhuyenMai = km.MaKhuyenMai "
              + "        AND YEAR(ndkm.NgayThuThap) = YEAR(CURRENT_DATE)"
              + "  ) "
              + "ON DUPLICATE KEY UPDATE "
              + "  NgayThuThap = CURRENT_TIMESTAMP, "
              + "  TrangThai = 'CHUA_DUNG', "
              + "  NgaySuDung = NULL, "
              + "  MaDonHangDaDung = NULL",
          userId);
      if (granted > 0 && notifications != null) {
        notifications.notifyUser(
            userId,
            "Chúc mừng tháng sinh nhật từ YoFaSo!",
            "YoFaSo gửi tặng bạn mã ưu đãi BIRTHDAY15 giảm 15% (tối đa 150.000đ) trong ví voucher, áp dụng cho 1 đơn hàng suốt tháng sinh nhật!",
            "KHUYEN_MAI",
            "/promotions");
      }
    } catch (Exception ignored) {
      // Không chặn luồng thông tin cá nhân
    }
  }

  /** BCrypt giới hạn 72 byte, yêu cầu có chữ và số thay vì chỉ kiểm tra số ký tự. */
  public static void validatePassword(String value) {
    Problem.require(
        value.length() >= 10
            && value.getBytes(java.nio.charset.StandardCharsets.UTF_8).length <= 72
            && value.chars().anyMatch(Character::isLetter)
            && value.chars().anyMatch(Character::isDigit),
        422,
        "PASSWORD_WEAK",
        "Mật khẩu cần ít nhất 10 ký tự, có chữ/số và tối đa 72 byte UTF-8.");
  }
}
