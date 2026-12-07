package com.yofaso.shop.order;

import com.yofaso.shop.common.*;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.util.*;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

/** Giỏ hàng và đơn riêng của khách; API staff tách khỏi API khách. */
@RestController
@RequestMapping("/api/v1")
public class OrderController {
  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record Item(
      @NotBlank @Size(max = 20) String variantId,
      @Min(1) @Max(9999) int quantity,
      @Size(max = 20) String sessionId) {
    public Item(String variantId, int quantity) {
      this(variantId, quantity, null);
    }
  }

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record CancelRequest(@Size(max = 255) String reason) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record ReturnRequest(
      @NotBlank @Size(max = 255) String reason,
      @Pattern(regexp = "^(SHOWROOM|WAREHOUSE)$") String returnMethod) {}

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record Checkout(
      @Size(max = 20) String addressId,
      @NotEmpty @Size(max = 50) List<@Valid Item> items,
      @Size(max = 50) String voucher,
      @Size(max = 20) String customerId,
      @DecimalMin("0") BigDecimal cashReceived,
      @Pattern(
              regexp =
                  "^(COD_TIEN_MAT_KHI_NHAN|VIETQR_CHUYEN_KHOAN_ONLINE|TIEN_MAT_TAI_QUAY|VIETQR_TAI_QUAY|DIEM_THUONG|COD|VIETQR|QR|CARD)$")
          String paymentMethod,
      @Size(max = 20) String sessionId,
      @Min(0) @Max(500) Integer redeemPoints,
      Boolean useLoyaltyPoints,
      @Size(max = 120) String province) {
    public Checkout(
        String addressId,
        List<Item> items,
        String voucher,
        String customerId,
        BigDecimal cashReceived,
        String paymentMethod) {
      this(addressId, items, voucher, customerId, cashReceived, paymentMethod, null, null, null, null);
    }

    public Checkout(
        String addressId,
        List<Item> items,
        String voucher,
        String customerId,
        BigDecimal cashReceived,
        String paymentMethod,
        String sessionId) {
      this(addressId, items, voucher, customerId, cashReceived, paymentMethod, sessionId, null, null, null);
    }

    public Checkout(
        String addressId,
        List<Item> items,
        String voucher,
        String customerId,
        BigDecimal cashReceived,
        String paymentMethod,
        String sessionId,
        Integer redeemPoints,
        Boolean useLoyaltyPoints) {
      this(addressId, items, voucher, customerId, cashReceived, paymentMethod, sessionId, redeemPoints, useLoyaltyPoints, null);
    }
  }

  private final Db db;
  private final OrderService orders;

  /** Nhận service đặt hàng và repository giỏ. */
  public OrderController(Db db, OrderService orders) {
    this.db = db;
    this.orders = orders;
  }

  /** Giỏ cá nhân luôn dùng giá hiện tại, kèm thông tin sản phẩm và ảnh đại diện để hiển thị chính xác. */
  @GetMapping("/cart")
  public List<Map<String, Object>> cart(Authentication a) {
    var rows =
        db.rows(
            "SELECT c.MaChiTietGioHang AS id, c.MaBienThe AS variantId, c.SoLuong AS quantity, "
                + "b.MaSanPham AS productId, p.TenSanPham AS productName, b.TenMau AS colorName, "
                + "b.KichCo AS size, b.MaQuanLyHangHoa AS sku, "
                + "COALESCE(b.GiaKhuyenMai, b.GiaNiemYet) AS unitPrice, b.GiaNiemYet AS originalPrice, "
                + "b.SoLuongTonKho AS stock, b.TrangThai AS variantStatus, p.TrangThaiSanPham AS productStatus, "
                + "(SELECT h.MaHinhAnh FROM HinhAnhSanPham h WHERE h.MaSanPham = b.MaSanPham "
                + " ORDER BY "
                + "   (COALESCE(h.DuongDanAnhGoc, '') NOT LIKE '%--ref%' AND h.MaMauSac = b.MaMauSac) DESC, "
                + "   (COALESCE(h.DuongDanAnhGoc, '') NOT LIKE '%--ref%' AND COALESCE(b.MaMauSac, '') <> '' "
                + "     AND SUBSTRING_INDEX(COALESCE(h.MaMauSac, ''), ',', 1) = SUBSTRING_INDEX(COALESCE(b.MaMauSac, ''), ',', 1)) DESC, "
                + "   (h.MaMauSac = b.MaMauSac) DESC, "
                + "   (COALESCE(h.DuongDanAnhGoc, '') NOT LIKE '%--ref%') DESC, "
                + "   h.LaAnhDaiDien DESC, h.ThuTuHienThi ASC, h.MaHinhAnh ASC LIMIT 1) AS imageId "
                + "FROM ChiTietGioHang c "
                + "JOIN GioHang g ON g.MaGioHang = c.MaGioHang "
                + "JOIN BienTheSanPham b ON b.MaBienThe = c.MaBienThe "
                + "JOIN SanPham p ON p.MaSanPham = b.MaSanPham "
                + "WHERE g.MaNguoiDung = ? "
                + "ORDER BY c.NgayThem DESC",
            a.getName());
    for (var r : rows) {
      if (r.get("imageId") != null) {
        r.put("coverUrl", "/api/v1/catalog/images/" + r.get("imageId") + "/content?kind=original");
      }
    }
    return rows;
  }

  /** Đặt số lượng tuyệt đối để retry PUT không cộng thêm hàng. */
  @PutMapping("/cart/items")
  @Transactional
  public List<Map<String, Object>> cartItem(Authentication a, @Valid @RequestBody Item b) {
    db.one("SELECT MaNguoiDung FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE", a.getName());
    var v =
        db.one(
            "SELECT b.SoLuongTonKho,b.TrangThai,p.TrangThaiSanPham FROM BienTheSanPham b JOIN"
                + " SanPham p ON p.MaSanPham=b.MaSanPham WHERE b.MaBienThe=?",
            b.variantId());
    int availableStock = ((Number) v.get("SoLuongTonKho")).intValue();
    String variantStatus = Db.text(v, "TrangThai");
    String productStatus = Db.text(v, "TrangThaiSanPham");
    Problem.require(
        "DANG_BAN".equals(variantStatus)
            && "DANG_KINH_DOANH".equals(productStatus)
            && availableStock >= b.quantity(),
        409,
        "PRODUCT_UNAVAILABLE",
        availableStock <= 0
            ? "Sản phẩm hiện đã hết hàng."
            : (availableStock < b.quantity()
                ? "Chỉ còn " + availableStock + " sản phẩm trong kho."
                : "SKU ngừng bán hoặc không đủ tồn."),
        Map.of(
            "variantId", b.variantId(),
            "availableStock", Math.max(0, availableStock),
            "variantStatus", variantStatus,
            "productStatus", productStatus));
    var g = db.rows("SELECT MaGioHang FROM GioHang WHERE MaNguoiDung=?", a.getName());
    String gid = g.isEmpty() ? Db.id("GH") : Db.text(g.getFirst(), "MaGioHang");
    if (g.isEmpty())
      db.exec("INSERT INTO GioHang(MaGioHang,MaNguoiDung) VALUES(?,?)", gid, a.getName());
    db.exec("DELETE FROM ChiTietGioHang WHERE MaGioHang=? AND MaBienThe=?", gid, b.variantId());
    db.exec(
        "INSERT INTO ChiTietGioHang(MaChiTietGioHang,MaGioHang,MaBienThe,SoLuong) VALUES(?,?,?,?)",
        Db.id("CTGH"),
        gid,
        b.variantId(),
        b.quantity());
    // Auto-advance matching AI outfit suggestions when customer adds recommended SKU to cart
    db.exec(
        "UPDATE GoiYPhoiDo SET TrangThaiTuongTac='DA_THEM_GIO_HANG'"
            + " WHERE MaBienTheGoiY=? AND TrangThaiTuongTac IN ('CHUA_XEM','DA_THU_THEM')"
            + " AND MaPhienThuDo IN (SELECT MaPhienThuDo FROM PhienThuDoAo WHERE MaNguoiDung=?)",
        b.variantId(),
        a.getName());
    return cart(a);
  }

  /** Xóa SKU khỏi giỏ của chính mình. */
  @DeleteMapping("/cart/items/{id}")
  public Map<String, Object> remove(Authentication a, @PathVariable String id) {
    db.exec(
        "DELETE FROM ChiTietGioHang WHERE MaBienThe=? AND MaGioHang IN (SELECT MaGioHang FROM"
            + " GioHang WHERE MaNguoiDung=?)",
        id,
        a.getName());
    return Map.of("deleted", true);
  }

  /** Checkout COD, key chống tạo hai đơn khi mạng chập chờn. */
  @PostMapping("/orders")
  @ResponseStatus(org.springframework.http.HttpStatus.CREATED)
  public Map<String, Object> create(
      Authentication a,
      @RequestHeader("Idempotency-Key") String key,
      @Valid @RequestBody Checkout b) {
    Problem.require(
        b.addressId() != null && b.customerId() == null && b.cashReceived() == null,
        422,
        "CHECKOUT_INVALID",
        "Đơn online cần addressId và không có field POS.");
    return orders.create(a.getName(), key, b, false);
  }

  /** Lịch sử đơn riêng, không nhận userId để xem người khác; trả kèm preview sản phẩm. */
  @GetMapping("/orders")
  public List<Map<String, Object>> list(
      Authentication a,
      @RequestParam(defaultValue = "0") int page,
      @RequestParam(defaultValue = "20") int size) {
    return orders.listForUser(a.getName(), page, size);
  }

  /** Chi tiết đơn được kiểm tra ownership. */
  @GetMapping("/orders/{id}")
  public Map<String, Object> detail(Authentication a, @PathVariable String id) {
    orders.own(id, a.getName());
    return orders.detail(id);
  }

  /** Khách chỉ hủy trước khi đóng gói, hoàn tồn nguyên tử và lưu lý do hủy nếu có. */
  @PostMapping("/orders/{id}/cancel")
  public Map<String, Object> cancel(
      Authentication a,
      @PathVariable String id,
      @Valid @RequestBody(required = false) CancelRequest body) {
    return orders.cancel(id, a.getName(), true, false, true, body == null ? null : body.reason(), null);
  }

  /** Khách gửi yêu cầu đổi/trả hàng trong vòng 7 ngày kể từ khi đơn hoàn tất. */
  @PostMapping("/orders/{id}/return-request")
  public Map<String, Object> returnRequest(
      Authentication a,
      @PathVariable String id,
      @Valid @RequestBody ReturnRequest body) {
    return orders.requestReturn(id, a.getName(), body.reason(), body.returnMethod());
  }

  /** Voucher đang hiệu lực theo kênh (ONLINE/POS) và ngữ cảnh khách hàng (đồng bộ 2 chiều Mobile <-> POS). */
  @GetMapping("/promotions")
  public List<Map<String, Object>> promotions(
      Authentication a,
      @RequestParam(defaultValue = "ONLINE") String channel,
      @RequestParam(required = false) String customerId,
      @RequestParam(required = false) BigDecimal subtotal) {
    boolean isStaff =
        a != null
            && a.getAuthorities().stream()
                .anyMatch(
                    g -> Set.of("ROLE_SHOP_ADMIN", "ROLE_STAFF_CASHIER").contains(g.getAuthority()));
    String resolvedCustomer =
        isStaff
            ? (customerId != null && !customerId.isBlank() ? customerId.trim() : null)
            : (a != null ? a.getName() : null);
    return orders.listPromotions(channel, resolvedCustomer, subtotal);
  }

  /** Thu thập voucher vào ví NguoiDung_KhuyenMai của khách hàng đang đăng nhập. */
  @PostMapping("/promotions/{code}/collect")
  public Map<String, Object> collectPromotion(Authentication a, @PathVariable String code) {
    return orders.collectPromotion(a.getName(), code);
  }

  /** Xem giảm giá Combo VTON -5% + Voucher + phí ship 3 vùng theo giá server, chưa tiêu lượt voucher. */
  @PostMapping("/promotions/quote")
  public Map<String, Object> quote(@Valid @RequestBody Checkout b, Authentication a) {
    boolean isPosStaff =
        a != null
            && b.addressId() == null
            && a.getAuthorities().stream()
                .anyMatch(
                    g -> Set.of("ROLE_SHOP_ADMIN", "ROLE_STAFF_CASHIER").contains(g.getAuthority()));
    String customerId = isPosStaff ? b.customerId() : (a != null ? a.getName() : null);
    String province = b.province();
    if (!isPosStaff && (province == null || province.isBlank()) && b.addressId() != null && !b.addressId().isBlank() && a != null) {
      var addrRows = db.rows("SELECT TinhThanhPho FROM SoDiaChi WHERE MaDiaChi=? AND MaNguoiDung=?", b.addressId(), a.getName());
      if (!addrRows.isEmpty()) {
        province = Db.text(addrRows.getFirst(), "TinhThanhPho");
      }
    }
    return orders.quoteOrder(
        customerId,
        b.items(),
        b.voucher(),
        b.sessionId(),
        b.redeemPoints(),
        Boolean.TRUE.equals(b.useLoyaltyPoints()),
        isPosStaff,
        false,
        province);
  }
}
