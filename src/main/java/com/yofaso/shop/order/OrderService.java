package com.yofaso.shop.order;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;

import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import com.yofaso.shop.auth.OtpMailSender;
import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Idempotency;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.notification.NotificationService;

/** Đặt hàng, snapshot giá, voucher và chuyển trạng thái có khóa chống bán lố. */
@Service
public class OrderService {
  private final Db db;
  private final InventoryService stock;
  private final Idempotency keys;
  private final NotificationService notifications;
  private final OtpMailSender mailSender;
  public static final String SUMMARY =
      "SELECT MaDonHang AS orderId,MaNguoiDung AS userId,KenhBanHang AS channel,TenNguoiNhan AS"
          + " recipientName,SoDienThoaiNhan AS phone,DiaChiGiaoChiTiet AS address,TrangThaiDonHang"
          + " AS status,SoLanGiao AS deliveryAttempts,TrangThaiThanhToan AS paymentStatus,PhuongThucThanhToan AS"
          + " paymentMethod,(PhuongThucThanhToan='VIETQR_CHUYEN_KHOAN_ONLINE'"
          + " AND TrangThaiThanhToan='CHUA_THANH_TOAN'"
          + " AND NgayTao <= CURRENT_TIMESTAMP - INTERVAL 15 MINUTE) AS paymentExpired,"
          + " TienGiamGia AS discount,PhiVanChuyen AS shippingFee,SoTienThuHo AS"
          + " collectAmount,MaNguoiGiaoHang AS shipperId,MaDonViVanChuyen AS carrierId,MaVanDonNgoai AS externalTrackingCode,"
          + " (SELECT TenDonVi FROM DonViVanChuyen WHERE MaDonViVanChuyen=DonHang.MaDonViVanChuyen) AS carrierName,"
          + " (SELECT SoDienThoaiLienHe FROM DonViVanChuyen WHERE MaDonViVanChuyen=DonHang.MaDonViVanChuyen) AS carrierPhone,"
          + " (SELECT MauUrlTraCuu FROM DonViVanChuyen WHERE MaDonViVanChuyen=DonHang.MaDonViVanChuyen) AS carrierTrackingTemplate,"
          + " MaCaLamViec AS shiftId,MaKhuyenMai AS promotionId,GhiChuDonHang AS orderNote,"
          + " AnhBangChungGiaoHang AS podKey,ThoiGianThanhToan AS paidAt,NgayCapNhat AS updatedAt,"
          + " (TrangThaiDonHang='TRA_HANG' AND NOT EXISTS (SELECT 1 FROM BienDongKho b"
          + " WHERE b.MaThamChieu=DonHang.MaDonHang AND (b.LoaiBienDong='NHAP_KHO_HANG_HOAN'"
          + " OR b.GhiChu='Hàng hoàn lỗi - chuyển kho chờ thanh lý')"
          + " AND COALESCE(b.GhiChu,'') <> 'Hủy giữ tồn')) AS returnPending,"
          + " (SELECT MaPhieuGiamGia FROM KhuyenMai WHERE MaKhuyenMai=DonHang.MaKhuyenMai) AS voucherCode,NgayTao AS createdAt,"
          + " (SELECT COALESCE(SUM(c.SoLuong * c.DonGiaLucDatHang), 0) FROM ChiTietDonHang c WHERE c.MaDonHang=DonHang.MaDonHang) AS subtotal"
          + " FROM DonHang";

  /** Tương thích unit test không dùng NotificationService. */
  public OrderService(Db db, InventoryService stock, Idempotency keys) {
    this(db, stock, keys, null, (OtpMailSender) null);
  }

  /** Tương thích unit test có NotificationService nhưng không cấu hình email. */
  public OrderService(
      Db db, InventoryService stock, Idempotency keys, NotificationService notifications) {
    this(db, stock, keys, notifications, (OtpMailSender) null);
  }

  private OrderService(
      Db db,
      InventoryService stock,
      Idempotency keys,
      NotificationService notifications,
      OtpMailSender mailSender) {
    this.db = db;
    this.stock = stock;
    this.keys = keys;
    this.notifications = notifications;
    this.mailSender = mailSender;
  }

  /** Nhận kho, idempotency, thông báo và email tùy chọn trong Spring context. */
  @Autowired
  public OrderService(
      Db db,
      InventoryService stock,
      Idempotency keys,
      NotificationService notifications,
      ObjectProvider<OtpMailSender> mailSenderProvider) {
    this(
        db,
        stock,
        keys,
        notifications,
        mailSenderProvider != null ? mailSenderProvider.getIfAvailable() : null);
  }

  private static final String VARIANT_IMAGE_ID_SUBQUERY =
      "(SELECT h.MaHinhAnh FROM HinhAnhSanPham h"
          + " JOIN BienTheSanPham b ON b.MaSanPham = h.MaSanPham"
          + " WHERE b.MaBienThe = c.MaBienThe"
          + " ORDER BY"
          + "   (COALESCE(h.DuongDanAnhGoc, '') NOT LIKE '%--ref%' AND h.MaMauSac = b.MaMauSac) DESC,"
          + "   (COALESCE(h.DuongDanAnhGoc, '') NOT LIKE '%--ref%'"
          + "     AND COALESCE(b.MaMauSac, '') <> ''"
          + "     AND SUBSTRING_INDEX(COALESCE(h.MaMauSac, ''), ',', 1) = SUBSTRING_INDEX(COALESCE(b.MaMauSac, ''), ',', 1)) DESC,"
          + "   (h.MaMauSac = b.MaMauSac) DESC,"
          + "   (COALESCE(h.DuongDanAnhGoc, '') NOT LIKE '%--ref%') DESC,"
          + "   h.LaAnhDaiDien DESC, h.ThuTuHienThi ASC, h.MaHinhAnh ASC LIMIT 1) AS imageId";

  /** Trả đơn cùng tổng giá tính từ snapshot dòng hàng và ảnh đúng biến thể màu. */
  public Map<String, Object> detail(String id) {
    var row = db.one(SUMMARY + " WHERE MaDonHang=?", id);
    var lines =
        db.rows(
            "SELECT c.MaChiTietDonHang AS orderLineId,c.MaBienThe AS variantId,c.TenSanPhamLucDatHang AS"
                + " productName,c.TenMauLucDatHang AS colorName,c.KichCoLucDatHang AS size,c.SoLuong AS"
                + " quantity,c.DonGiaLucDatHang AS unitPrice,c.MaPhienThuDo AS sessionId,"
                + "(SELECT dg.MaDanhGia FROM DanhGiaSanPham dg WHERE dg.MaChiTietDonHang = c.MaChiTietDonHang LIMIT 1) AS reviewId,"
                + "(SELECT dg.TrangThaiDuyet FROM DanhGiaSanPham dg WHERE dg.MaChiTietDonHang = c.MaChiTietDonHang LIMIT 1) AS reviewStatus,"
                + VARIANT_IMAGE_ID_SUBQUERY
                + " FROM ChiTietDonHang c WHERE c.MaDonHang=?",
            id);
    BigDecimal subtotal = BigDecimal.ZERO;
    for (var l : lines) {
      if (l.get("imageId") != null) {
        l.put("coverUrl", "/api/v1/catalog/images/" + l.get("imageId") + "/content?kind=original");
      }
      BigDecimal p = Db.money(l, "unitPrice");
      int q = ((Number) l.get("quantity")).intValue();
      subtotal = subtotal.add(p.multiply(BigDecimal.valueOf(q)));
    }
    row.put("items", lines);
    row.put("subtotal", subtotal);
    row.put(
        "total", subtotal.subtract(Db.money(row, "discount")).add(Db.money(row, "shippingFee")));
    enrichDeliveryMeta(row);
    enrichLoyaltyMeta(row);
    return row;
  }

  /** Chuẩn hóa đường dẫn ảnh POD bảo mật và phương thức thực thu khi giao hàng (đọc trực tiếp từ DonHang.PhuongThucThanhToan). */
  public void enrichDeliveryMeta(Map<String, Object> row) {
    if (row == null) return;
    String id = Db.text(row, "orderId");
    String podKey = Db.text(row, "podKey");
    row.put("hasPodPhoto", !podKey.isBlank());
    row.put("podPhotoUrl", podKey.isBlank() ? null : "/api/v1/orders/" + id + "/pod-photo");
    row.remove("podKey");
    String pm = Db.text(row, "paymentMethod");
    if ("COD_VIETQR_KHI_NHAN".equals(pm)) {
      row.put("collectedViaVietQr", true);
      row.put("collectedMethod", "VIETQR_SHOP_TAI_CUA");
    } else if ("HOAN_TAT".equals(row.get("status"))
        && "COD_TIEN_MAT_KHI_NHAN".equals(pm)) {
      row.put("collectedViaVietQr", false);
      row.put("collectedMethod", "TIEN_MAT");
    }
    String tpl = Db.text(row, "carrierTrackingTemplate");
    String trackingCode = Db.text(row, "externalTrackingCode");
    if (!tpl.isBlank() && !trackingCode.isBlank()) {
      row.put("carrierTrackingUrl", tpl.replace("{code}", trackingCode));
    } else {
      row.put("carrierTrackingUrl", null);
    }
    row.remove("carrierTrackingTemplate");
  }

  /** Bổ sung số điểm đã đổi và số tiền giảm từ điểm cho chi tiết đơn / biên lai POS từ sổ cái LichSuDiemThuong. */
  private void enrichLoyaltyMeta(Map<String, Object> row) {
    if (row == null) return;
    String id = Db.text(row, "orderId");
    if (id.isBlank()) return;
    int redeemed = 0;
    try {
      var ptsRows =
          db.rows(
              "SELECT COALESCE(SUM(ABS(SoDiemThayDoi)), 0) AS pts FROM LichSuDiemThuong"
                  + " WHERE MaDonHang=? AND LoaiGiaoDich='DOI_GIAM_GIA'",
              id);
      if (!ptsRows.isEmpty() && ptsRows.getFirst().get("pts") != null) {
        redeemed = ((Number) ptsRows.getFirst().get("pts")).intValue();
      }
    } catch (Exception ignored) {}
    row.put("pointsRedeemed", redeemed);
    row.put("pointsDiscount", BigDecimal.valueOf((long) redeemed * LOYALTY_VND_PER_POINT));
  }

  /** Lịch sử đơn của khách kèm snapshot dòng hàng, ảnh đúng biến thể màu và tổng tiền tính từ DB. */
  public List<Map<String, Object>> listForUser(String userId, int page, int size) {
    var rows =
        db.rows(
            SUMMARY
                + " WHERE MaNguoiDung=? ORDER BY NgayTao DESC,MaDonHang LIMIT ? OFFSET ?",
            userId,
            size,
            Db.offset(page, size));
    for (var r : rows) {
      String id = Db.text(r, "orderId");
      var lines =
          db.rows(
              "SELECT c.MaChiTietDonHang AS orderLineId,c.MaBienThe AS variantId,c.TenSanPhamLucDatHang AS"
                  + " productName,c.TenMauLucDatHang AS colorName,c.KichCoLucDatHang AS size,c.SoLuong AS"
                  + " quantity,c.DonGiaLucDatHang AS unitPrice,c.MaPhienThuDo AS sessionId,"
                  + "(SELECT dg.MaDanhGia FROM DanhGiaSanPham dg WHERE dg.MaChiTietDonHang = c.MaChiTietDonHang LIMIT 1) AS reviewId,"
                  + "(SELECT dg.TrangThaiDuyet FROM DanhGiaSanPham dg WHERE dg.MaChiTietDonHang = c.MaChiTietDonHang LIMIT 1) AS reviewStatus,"
                  + VARIANT_IMAGE_ID_SUBQUERY
                  + " FROM ChiTietDonHang c WHERE c.MaDonHang=?",
              id);
      BigDecimal subtotal = BigDecimal.ZERO;
      for (var l : lines) {
        if (l.get("imageId") != null) {
          l.put("coverUrl", "/api/v1/catalog/images/" + l.get("imageId") + "/content?kind=original");
        }
        BigDecimal p = Db.money(l, "unitPrice");
        int q = ((Number) l.get("quantity")).intValue();
        subtotal = subtotal.add(p.multiply(BigDecimal.valueOf(q)));
      }
      r.put("items", lines);
      r.put("subtotal", subtotal);
      r.put(
          "total", subtotal.subtract(Db.money(r, "discount")).add(Db.money(r, "shippingFee")));
      enrichDeliveryMeta(r);
      enrichLoyaltyMeta(r);
    }
    return rows;
  }

  /** Kiểm tra ownership hoặc vai trò staff ở caller, tránh IDOR. */
  public void own(String id, String owner) {
    db.one("SELECT MaDonHang FROM DonHang WHERE MaDonHang=? AND MaNguoiDung=?", id, owner);
  }

  /** Tạo online/POS; không nhận đơn giá, phí ship hay tổng tiền do client tính; khóa điểm thưởng & xử lý 3 ngưỡng VietQR. */
  @Transactional
  public Map<String, Object> create(
      String actor, String key, OrderController.Checkout b, boolean pos) {
    String scope = pos ? "POS_ORDER" : "ORDER";
    String old = keys.existing(actor, scope, key, b);
    if (old != null) return detail(old);
    String customer = pos ? b.customerId() : actor;
    Map<String, Object> address = null;
    if (!pos)
      address =
          db.one("SELECT * FROM SoDiaChi WHERE MaDiaChi=? AND MaNguoiDung=?", b.addressId(), actor);
    String shift = null;
    if (pos) {
      var s =
          db.one(
              "SELECT MaCaLamViec FROM CaLamViecThuNgan WHERE MaThuNgan=? AND TrangThaiCa='DANG_MO'"
                  + " FOR UPDATE",
              actor);
      shift = Db.text(s, "MaCaLamViec");
    }
    Map<String, Object> customerRow = null;
    int availablePoints = 0;
    if (customer != null && !customer.isBlank()) {
      customerRow =
          db.one(
              "SELECT MaNguoiDung,HoVaTen,SoDienThoai,DiemTichLuy,HangThanhVien FROM NguoiDung"
                  + " WHERE MaNguoiDung=? AND TrangThaiHoatDong='HOAT_DONG' FOR UPDATE",
              customer);
      availablePoints = ((Number) customerRow.getOrDefault("DiemTichLuy", 0)).intValue();
    } else {
      customer = null;
    }
    var items = new TreeMap<String, Integer>();
    var itemSessionHints = new HashMap<String, String>();
    for (var item : b.items()) {
      Problem.require(
          !items.containsKey(item.variantId()), 422, "DUPLICATE_VARIANT", "SKU bị lặp trong đơn.");
      items.put(item.variantId(), item.quantity());
      if (item.sessionId() != null && !item.sessionId().isBlank()) {
        itemSessionHints.put(item.variantId(), item.sessionId().trim());
      }
    }
    var snapshots = new ArrayList<Map<String, Object>>();
    var priceByVariant = new HashMap<String, BigDecimal>();
    BigDecimal subtotal = BigDecimal.ZERO;
    for (var e : items.entrySet()) {
      var v =
          db.one(
              "SELECT b.*,p.TenSanPham,p.TrangThaiSanPham FROM BienTheSanPham b JOIN SanPham p ON"
                  + " p.MaSanPham=b.MaSanPham WHERE b.MaBienThe=? FOR UPDATE",
              e.getKey());
      Problem.require(
          "DANG_KINH_DOANH".equals(v.get("TrangThaiSanPham"))
              && "DANG_BAN".equals(v.get("TrangThai")),
          409,
          "PRODUCT_UNAVAILABLE",
          "Sản phẩm/SKU đã ngừng bán.",
          Map.of(
              "variantId", e.getKey(),
              "availableStock", Math.max(0, ((Number) v.getOrDefault("SoLuongTonKho", 0)).intValue())));
      var price =
          v.get("GiaKhuyenMai") == null ? Db.money(v, "GiaNiemYet") : Db.money(v, "GiaKhuyenMai");
      v.put("quantity", e.getValue());
      v.put("unitPrice", price);
      snapshots.add(v);
      priceByVariant.put(e.getKey(), price);
      subtotal = subtotal.add(price.multiply(BigDecimal.valueOf(e.getValue())));
    }
    String orderProvince = address == null ? b.province() : Db.text(address, "TinhThanhPho");
    var quote =
        computeQuote(
            customer,
            items,
            priceByVariant,
            itemSessionHints,
            b.voucher(),
            b.sessionId(),
            b.redeemPoints(),
            Boolean.TRUE.equals(b.useLoyaltyPoints()),
            availablePoints,
            pos,
            true,
            orderProvince);
    BigDecimal comboDiscount = quote.comboDiscount();
    BigDecimal discount = quote.totalDiscount();
    BigDecimal shippingFee = quote.shippingFee();
    BigDecimal total = quote.total();
    String id = keys.resourceId(actor, scope, key, "DH");
    String method = pos ? "TIEN_MAT_TAI_QUAY" : "COD_TIEN_MAT_KHI_NHAN";
    boolean isVietQr = false;
    if (b.paymentMethod() != null) {
      String reqMethod = b.paymentMethod().trim().toUpperCase(Locale.ROOT);
      if ("DIEM_THUONG".equals(reqMethod)) {
        throw new Problem(
            422,
            "PAYMENT_METHOD_INVALID",
            "Điểm thưởng chỉ là hình thức giảm trừ tiền đơn hàng như voucher, không phải phương thức thanh toán.");
      } else if (pos) {
        if (Set.of("VIETQR", "QR", "CARD", "VIETQR_TAI_QUAY").contains(reqMethod)) {
          method = "VIETQR_TAI_QUAY";
          isVietQr = true;
        }
      } else if (Set.of("VIETQR", "QR", "VIETQR_CHUYEN_KHOAN_ONLINE").contains(reqMethod)) {
        method = "VIETQR_CHUYEN_KHOAN_ONLINE";
        isVietQr = true;
      }
    }

    // Xử lý ngưỡng thanh toán VietQR khi đổi điểm/voucher: đơn 0đ giữ PTTT nền theo kênh và ghi nhận DA_THANH_TOAN
    boolean zeroTotalOrder = total.compareTo(BigDecimal.ZERO) == 0;
    if (zeroTotalOrder) {
      method = pos ? "TIEN_MAT_TAI_QUAY" : "COD_TIEN_MAT_KHI_NHAN";
      isVietQr = false;
    } else if (isVietQr
        && total.compareTo(BigDecimal.ZERO) > 0
        && total.compareTo(VIETQR_MIN_AMOUNT) < 0) {
      throw new Problem(
          422,
          "VIETQR_MIN_AMOUNT",
          "Chuyển khoản VietQR áp dụng cho số tiền thanh toán từ 10.000đ. Vui lòng chọn tiền mặt/COD hoặc điều chỉnh số điểm quy đổi.",
          Map.of("finalAmount", total, "minAmount", VIETQR_MIN_AMOUNT));
    }

    if (!pos && isVietQr && total.compareTo(BigDecimal.ZERO) > 0 && customer != null) {
      long pendingVietQr =
          db.count(
              "SELECT COUNT(*) FROM DonHang WHERE MaNguoiDung=? AND KenhBanHang='ONLINE_APP'"
                  + " AND PhuongThucThanhToan='VIETQR_CHUYEN_KHOAN_ONLINE'"
                  + " AND TrangThaiDonHang='CHO_XAC_NHAN' AND TrangThaiThanhToan='CHUA_THANH_TOAN'"
                  + " AND NgayTao > CURRENT_TIMESTAMP - INTERVAL 15 MINUTE",
              customer);
      Problem.require(
          pendingVietQr < MAX_PENDING_VIETQR_ORDERS,
          429,
          "TOO_MANY_PENDING_ORDERS",
          "Bạn đang có tối đa " + MAX_PENDING_VIETQR_ORDERS + " đơn chờ thanh toán VietQR. Vui lòng hoàn tất thanh toán hoặc hủy bớt đơn trước khi đặt đơn mới.");
    }

    if (pos && total.compareTo(BigDecimal.ZERO) > 0) {
      Problem.require(
          b.cashReceived() != null && b.cashReceived().compareTo(total) >= 0,
          422,
          "CASH_INSUFFICIENT",
          "Số tiền khách đưa chưa đủ.");
    }

    String name =
        pos
            ? (customerRow == null
                ? "Khách tại quầy"
                : Db.text(customerRow, "HoVaTen"))
            : Db.text(address, "TenNguoiNhan");
    String phone =
        pos
            ? (customerRow != null && !Db.text(customerRow, "SoDienThoai").isBlank()
                ? Db.text(customerRow, "SoDienThoai")
                : "0000000000")
            : Db.text(address, "SoDienThoaiNhan");
    String addressText =
        pos
            ? null
            : Db.text(address, "SoNhaTenDuong")
                + ", "
                + Db.text(address, "PhuongXa")
                + ", "
                + Db.text(address, "TinhThanhPho");
    Problem.require(addressText == null || addressText.length() <= 255, 422, "ADDRESS_TOO_LONG",
        "Địa chỉ giao hàng vượt 255 ký tự; cập nhật sổ địa chỉ trước khi đặt hàng.");
    List<String> noteParts = new ArrayList<>();
    if (comboDiscount.compareTo(BigDecimal.ZERO) > 0) {
      noteParts.add("Ưu đãi Combo VTON -5%: -" + comboDiscount.setScale(0, RoundingMode.HALF_UP) + "đ");
    }
    if (quote.voucherCode() != null && quote.voucherDiscount().compareTo(BigDecimal.ZERO) > 0) {
      noteParts.add("Voucher " + quote.voucherCode() + ": -" + quote.voucherDiscount().setScale(0, RoundingMode.HALF_UP) + "đ");
    }
    if (quote.redeemedPoints() > 0 && quote.pointsDiscount().compareTo(BigDecimal.ZERO) > 0) {
      noteParts.add("Đổi " + quote.redeemedPoints() + " điểm thưởng: -" + quote.pointsDiscount().setScale(0, RoundingMode.HALF_UP) + "đ");
    }
    String orderNote = noteParts.isEmpty() ? null : String.join(" | ", noteParts);
    if (orderNote != null && orderNote.length() > 255) orderNote = orderNote.substring(0, 255);

    boolean paidNow = pos || zeroTotalOrder;
    db.exec(
        "INSERT INTO"
            + " DonHang(MaDonHang,MaNguoiDung,KenhBanHang,MaThuNgan,MaCaLamViec,MaDiaChiGiaoHang,TenNguoiNhan,SoDienThoaiNhan,DiaChiGiaoChiTiet,TienGiamGia,PhiVanChuyen,PhuongThucThanhToan,TrangThaiThanhToan,TrangThaiDonHang,SoTienThuHo,MaKhuyenMai,GhiChuDonHang)"
            + " VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
        id,
        customer,
        pos ? "TAI_QUAY_POS" : "ONLINE_APP",
        pos ? actor : null,
        pos ? shift : null,
        pos ? null : b.addressId(),
        name,
        phone,
        addressText,
        discount,
        shippingFee,
        method,
        paidNow ? "DA_THANH_TOAN" : "CHUA_THANH_TOAN",
        pos ? "HOAN_TAT" : "CHO_XAC_NHAN",
        (paidNow || isVietQr) ? BigDecimal.ZERO : total,
        quote.promotionId(),
        orderNote);
    if (quote.promotionId() != null && customer != null) {
      db.exec(
          "INSERT INTO NguoiDung_KhuyenMai (MaNguoiDung, MaKhuyenMai, NgayThuThap, TrangThai, NgaySuDung, MaDonHangDaDung) "
              + "VALUES (?, ?, CURRENT_TIMESTAMP, 'DA_DUNG', CURRENT_TIMESTAMP, ?) "
              + "ON DUPLICATE KEY UPDATE TrangThai='DA_DUNG', NgaySuDung=CURRENT_TIMESTAMP, MaDonHangDaDung=VALUES(MaDonHangDaDung)",
          customer, quote.promotionId(), id);
    }
    if (paidNow) {
      db.exec("UPDATE DonHang SET ThoiGianThanhToan=CURRENT_TIMESTAMP WHERE MaDonHang=?", id);
    }
    // Trừ điểm thưởng đã quy đổi ngay khi tạo đơn và ghi sổ cái LichSuDiemThuong (trong cùng transaction khóa FOR UPDATE)
    if (customer != null && quote.redeemedPoints() > 0) {
      int balanceAfterRedeem = Math.max(0, availablePoints - quote.redeemedPoints());
      db.exec("UPDATE NguoiDung SET DiemTichLuy=? WHERE MaNguoiDung=?", balanceAfterRedeem, customer);
      recordLoyaltyLedger(
          customer,
          id,
          "DOI_GIAM_GIA",
          -quote.redeemedPoints(),
          balanceAfterRedeem,
          "Đổi " + quote.redeemedPoints() + " điểm giảm "
              + quote.pointsDiscount().setScale(0, RoundingMode.HALF_UP) + "đ cho đơn #" + id);
    }
    for (var v : snapshots) {
      String variant = Db.text(v, "MaBienThe");
      int quantity = (int) v.get("quantity");
      String lineSessionId = quote.variantSessionMap().get(variant);
      stock.move(
          variant,
          -quantity,
          pos ? "BAN_TAI_QUAY" : "GIU_HANG_ONLINE",
          id,
          actor,
          "Giữ tồn khi tạo đơn");
      db.exec(
          "INSERT INTO"
              + " ChiTietDonHang(MaChiTietDonHang,MaDonHang,MaBienThe,TenSanPhamLucDatHang,TenMauLucDatHang,KichCoLucDatHang,SoLuong,DonGiaLucDatHang,MaPhienThuDo)"
              + " VALUES(?,?,?,?,?,?,?,?,?)",
          Db.id("CTDH"),
          id,
          variant,
          v.get("TenSanPham"),
          v.get("TenMau"),
          v.get("KichCo"),
          quantity,
          v.get("unitPrice"),
          lineSessionId);
    }
    if (!pos)
      db.exec(
          "DELETE FROM ChiTietGioHang WHERE MaGioHang IN (SELECT MaGioHang FROM GioHang WHERE"
              + " MaNguoiDung=?) AND MaBienThe IN (SELECT MaBienThe FROM ChiTietDonHang WHERE"
              + " MaDonHang=?)",
          actor,
          id);
    if (pos) {
      markSuggestionsPurchased(customer, id, b.sessionId());
      awardOrderLoyalty(customer, id);
    }
    keys.complete(actor, scope, key, id);
    db.audit(actor, "ORDER_CREATE", id);
    if (customer != null) notice(customer, id, "Đơn hàng #" + id + " đã được tạo thành công.");
    if (!pos) {
      notifyRole(
          "ROLE_STAFF_WAREHOUSE",
          "Đơn hàng online mới #" + id,
          "Khách " + name + " vừa đặt đơn hàng mới (" + snapshots.size() + " dòng hàng). Vui lòng tiếp nhận đóng gói.",
          "DON_HANG",
          "/warehouse/fulfillment?tab=pick");
      notifyRole(
          "ROLE_SHOP_ADMIN",
          "Đơn hàng mới #" + id,
          "Đơn hàng online #" + id + " từ " + name + " (" + total.setScale(0, RoundingMode.HALF_UP) + "đ).",
          "DON_HANG",
          "/admin/dashboard?tab=operations&order=" + id);
    }
    return detail(id);
  }

  private static final BigDecimal FREE_SHIP_THRESHOLD = BigDecimal.valueOf(1_000_000);
  private static final BigDecimal DEFAULT_SHIPPING_FEE = BigDecimal.valueOf(30_000);
  private static final BigDecimal SHIPPING_FEE_DANANG = BigDecimal.valueOf(20_000);
  private static final BigDecimal SHIPPING_FEE_CENTRAL = BigDecimal.valueOf(30_000);
  private static final BigDecimal SHIPPING_FEE_NATIONAL = BigDecimal.valueOf(35_000);
  public static final int RETURN_WINDOW_DAYS = 7;
  public static final int MAX_PENDING_VIETQR_ORDERS = 3;
  public static final int LOYALTY_POINT_STEP = 10;
  public static final int LOYALTY_VND_PER_POINT = 100;
  public static final int LOYALTY_MAX_REDEEM_POINTS = 500;
  public static final BigDecimal VIETQR_MIN_AMOUNT = BigDecimal.valueOf(10_000);

  private static final Set<String> PERSONAL_VOUCHER_CODES =
      Set.of("BIRTHDAY15", "VIPGOLD15", "YOFASO10", "YOFASO15", "VTON5", "VTON100", "WALKIN100K");
  private static final List<String> CENTRAL_NEARBY_PROVINCES =
      List.of(
          "hue", "quang tri", "quang binh", "quang nam", "quang ngai", "kon tum",
          "gia lai", "binh dinh", "ha tinh", "nghe an", "khanh hoa", "dak lak", "phu yen");
  private static final String VOUCHER_HOLDING_ORDER_CLAUSE =
      " (TrangThaiDonHang NOT IN ('DA_HUY', 'TRA_HANG')"
          + " OR (TrangThaiDonHang='TRA_HANG' AND NOT EXISTS ("
          + "   SELECT 1 FROM BienDongKho bdk WHERE bdk.MaThamChieu=DonHang.MaDonHang"
          + "   AND bdk.LoaiBienDong='NHAP_KHO_HANG_HOAN' AND COALESCE(bdk.GhiChu,'') <> 'Hủy giữ tồn')))";

  public record ShippingZone(BigDecimal fee, String zoneCode, String zoneLabel) {}

  /** Tính phí vận chuyển 3 vùng xuất phát từ Showroom Đà Nẵng (0 gọi API ngoài). */
  public static ShippingZone resolveShippingZone(String province) {
    if (province == null || province.isBlank()) {
      return new ShippingZone(DEFAULT_SHIPPING_FEE, "STANDARD", "Tiêu chuẩn (chưa chọn tỉnh/thành)");
    }
    String norm =
        java.text.Normalizer.normalize(province.strip().toLowerCase(Locale.ROOT), java.text.Normalizer.Form.NFD)
            .replaceAll("\\p{M}", "")
            .replace('đ', 'd')
            .replaceAll("\\s+", " ");
    if (norm.contains("da nang")) {
      return new ShippingZone(SHIPPING_FEE_DANANG, "NOI_THANH_DA_NANG", "Nội thành Đà Nẵng");
    }
    for (String central : CENTRAL_NEARBY_PROVINCES) {
      if (norm.contains(central)) {
        return new ShippingZone(SHIPPING_FEE_CENTRAL, "CAN_VUNG_MIEN_TRUNG", "Miền Trung cận vùng");
      }
    }
    return new ShippingZone(SHIPPING_FEE_NATIONAL, "LIEN_MIEN", "Liên miền toàn quốc");
  }

  private record QuoteInternal(
      BigDecimal subtotal,
      BigDecimal comboDiscount,
      List<String> comboVariantIds,
      String comboSessionId,
      BigDecimal voucherDiscount,
      String voucherCode,
      String voucherName,
      String voucherType,
      String promotionId,
      int availablePoints,
      int maxRedeemablePoints,
      int redeemedPoints,
      BigDecimal pointsDiscount,
      BigDecimal totalDiscount,
      BigDecimal baseShippingFee,
      BigDecimal shippingFee,
      String shippingZoneCode,
      String shippingZone,
      String shippingFreeReason,
      BigDecimal total,
      boolean vietQrAllowed,
      List<Map<String, Object>> discountDetails,
      Map<String, String> variantSessionMap,
      String voucherWarning) {}

  /** Báo giá tương thích ngược (không truyền tham số điểm thưởng). */
  public Map<String, Object> quoteOrder(
      String customerId,
      List<OrderController.Item> rawItems,
      String voucherCode,
      String requestSessionId,
      boolean pos,
      boolean consume) {
    return quoteOrder(customerId, rawItems, voucherCode, requestSessionId, null, false, pos, consume, null);
  }

  /** Báo giá tương thích ngược (chưa truyền province). */
  public Map<String, Object> quoteOrder(
      String customerId,
      List<OrderController.Item> rawItems,
      String voucherCode,
      String requestSessionId,
      Integer redeemPoints,
      boolean useLoyaltyPoints,
      boolean pos,
      boolean consume) {
    return quoteOrder(customerId, rawItems, voucherCode, requestSessionId, redeemPoints, useLoyaltyPoints, pos, consume, null);
  }

  /** Báo giá chính thức phía server: Combo VTON -5% -> Voucher -> Đổi điểm bội số 10 (tối đa 500 điểm) + phí ship 3 vùng. */
  public Map<String, Object> quoteOrder(
      String customerId,
      List<OrderController.Item> rawItems,
      String voucherCode,
      String requestSessionId,
      Integer redeemPoints,
      boolean useLoyaltyPoints,
      boolean pos,
      boolean consume,
      String province) {
    var items = new TreeMap<String, Integer>();
    var hints = new HashMap<String, String>();
    for (var item : rawItems) {
      items.merge(item.variantId(), item.quantity(), Integer::sum);
      if (item.sessionId() != null && !item.sessionId().isBlank()) {
        hints.put(item.variantId(), item.sessionId().trim());
      }
    }
    var prices = new HashMap<String, BigDecimal>();
    for (String vid : items.keySet()) {
      var v = db.one("SELECT COALESCE(GiaKhuyenMai,GiaNiemYet) AS price FROM BienTheSanPham WHERE MaBienThe=?", vid);
      prices.put(vid, Db.money(v, "price"));
    }
    int availablePoints = 0;
    if (customerId != null && !customerId.isBlank()) {
      var uRows = db.rows("SELECT DiemTichLuy FROM NguoiDung WHERE MaNguoiDung=?", customerId);
      if (!uRows.isEmpty() && uRows.getFirst().get("DiemTichLuy") != null) {
        availablePoints = ((Number) uRows.getFirst().get("DiemTichLuy")).intValue();
      }
    }
    var q =
        computeQuote(
            customerId,
            items,
            prices,
            hints,
            voucherCode,
            requestSessionId,
            redeemPoints,
            useLoyaltyPoints,
            availablePoints,
            pos,
            consume,
            province);
    var res = new LinkedHashMap<String, Object>();
    res.put("subtotal", q.subtotal());
    res.put("comboEligible", q.comboDiscount().compareTo(BigDecimal.ZERO) > 0);
    res.put("comboDiscount", q.comboDiscount());
    res.put("comboVariantIds", q.comboVariantIds());
    res.put("comboSessionId", q.comboSessionId());
    res.put("voucherDiscount", q.voucherDiscount());
    res.put("voucherCode", q.voucherCode());
    res.put("voucherName", q.voucherName());
    res.put("voucherType", q.voucherType());
    res.put("promotionId", q.promotionId());
    res.put("availablePoints", q.availablePoints());
    res.put("maxRedeemablePoints", q.maxRedeemablePoints());
    res.put("redeemedPoints", q.redeemedPoints());
    res.put("pointsDiscount", q.pointsDiscount());
    res.put("discount", q.totalDiscount());
    res.put("totalDiscount", q.totalDiscount());
    res.put("shippingFee", q.shippingFee());
    res.put("shippingZoneCode", q.shippingZoneCode());
    res.put("shippingZone", q.shippingZone());
    res.put(
        "shippingDiscount",
        !pos && q.subtotal().compareTo(BigDecimal.ZERO) > 0 && q.shippingFee().compareTo(BigDecimal.ZERO) == 0
            ? q.baseShippingFee()
            : BigDecimal.ZERO);
    res.put("shippingFreeReason", q.shippingFreeReason());
    res.put("total", q.total());
    res.put("finalAmount", q.total());
    res.put("vietQrAllowed", q.vietQrAllowed());
    res.put("discountDetails", q.discountDetails());
    if (q.voucherWarning() != null) res.put("voucherWarning", q.voucherWarning());
    return res;
  }

  /** Danh sách voucher theo kênh (ONLINE/POS) và khách hàng, đồng bộ 2 chiều trạng thái đã dùng Mobile <-> POS. */
  public List<Map<String, Object>> listPromotions(String channel, String customerId, BigDecimal subtotal) {
    boolean isPos = "POS".equalsIgnoreCase(channel);
    var rows =
        db.rows(
            "SELECT MaKhuyenMai AS promotionId,MaPhieuGiamGia AS code,TenChuongTrinh AS name,LoaiGiamGia AS type,"
                + "GiaTriGiam AS value,GiaTriDonHangToiThieu AS minimumTotal,GiamToiDa AS maxDiscount,"
                + "SoLuongPhatHanh AS quantity,SoLuongDaDung AS usedCount,"
                + "NgayBatDau AS startsAt,NgayKetThuc AS expiresAt,TrangThai AS status"
                + " FROM KhuyenMai WHERE TrangThai='DANG_DIEN_RA'"
                + " AND NgayBatDau<=CURRENT_TIMESTAMP AND NgayKetThuc>=CURRENT_TIMESTAMP"
                + " AND SoLuongDaDung<SoLuongPhatHanh"
                + (isPos ? " AND LoaiGiamGia<>'MIEN_PHI_VAN_CHUYEN'" : "")
                + " ORDER BY GiaTriGiam DESC, MaKhuyenMai");

    String tier = "DONG";
    boolean isCustomerAccount = false;
    boolean inBirthMonth = false;
    boolean hasPriorOrder = false;
    boolean hasVtonSession = false;
    Map<String, String> usedOrderByPromo = new HashMap<>();
    Map<String, String> usedOrderStatusByPromo = new HashMap<>();
    Map<String, String> usedBirthdayThisYear = new HashMap<>();
    Map<String, String> usedBirthdayStatusThisYear = new HashMap<>();
    Map<String, Map<String, Object>> walletByPromo = new HashMap<>();

    if (customerId != null && !customerId.isBlank()) {
      var uRows = db.rows("SELECT HangThanhVien, NgaySinh FROM NguoiDung WHERE MaNguoiDung=?", customerId);
      if (!uRows.isEmpty()) {
        tier = Db.text(uRows.getFirst(), "HangThanhVien");
        Object rawDob = uRows.getFirst().get("NgaySinh");
        if (rawDob != null) {
          try {
            java.time.LocalDate dob =
                rawDob instanceof java.sql.Date sd
                    ? sd.toLocalDate()
                    : java.time.LocalDate.parse(rawDob.toString().substring(0, 10));
            inBirthMonth = dob.getMonthValue() == java.time.LocalDate.now().getMonthValue();
          } catch (Exception ignored) {}
        }
      }
      isCustomerAccount =
          db.count(
                  "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro vt ON vt.MaVaiTro=nv.MaVaiTro"
                      + " WHERE nv.MaNguoiDung=? AND vt.TenVaiTro='ROLE_CUSTOMER'",
                  customerId)
              > 0;
      hasPriorOrder =
          db.count("SELECT COUNT(*) FROM DonHang WHERE MaNguoiDung=? AND" + VOUCHER_HOLDING_ORDER_CLAUSE, customerId) > 0;
      hasVtonSession =
          db.count(
                  "SELECT COUNT(*) FROM PhienThuDoAo WHERE MaNguoiDung=? AND TrangThaiPhien='THANH_CONG'",
                  customerId)
              > 0;
      for (var ur :
          db.rows(
              "SELECT MaKhuyenMai, MaDonHang, TrangThaiDonHang, YEAR(NgayTao) AS yr FROM DonHang"
                  + " WHERE MaNguoiDung=? AND MaKhuyenMai IS NOT NULL AND" + VOUCHER_HOLDING_ORDER_CLAUSE
                  + " ORDER BY NgayTao DESC",
              customerId)) {
        String pid = Db.text(ur, "MaKhuyenMai");
        String oid = Db.text(ur, "MaDonHang");
        String ost = Db.text(ur, "TrangThaiDonHang");
        if (!usedOrderByPromo.containsKey(pid)) {
          usedOrderByPromo.put(pid, oid);
          usedOrderStatusByPromo.put(pid, ost);
        }
        int yr = ur.get("yr") instanceof Number n ? n.intValue() : 0;
        if (yr == java.time.LocalDate.now().getYear() && !usedBirthdayThisYear.containsKey(pid)) {
          usedBirthdayThisYear.put(pid, oid);
          usedBirthdayStatusThisYear.put(pid, ost);
        }
      }
      for (var wr :
          db.rows(
              "SELECT MaKhuyenMai, TrangThai, NgayThuThap, MaDonHangDaDung FROM NguoiDung_KhuyenMai"
                  + " WHERE MaNguoiDung=?",
              customerId)) {
        walletByPromo.put(Db.text(wr, "MaKhuyenMai"), wr);
      }
    }

    List<Map<String, Object>> result = new ArrayList<>();
    for (var r : rows) {
      var item = new LinkedHashMap<String, Object>(r);
      String promoId = Db.text(r, "promotionId");
      String code = Db.text(r, "code").toUpperCase(Locale.ROOT);
      BigDecimal minTotal = Db.money(r, "minimumTotal");
      boolean personal = PERSONAL_VOUCHER_CODES.contains(code);
      String audience =
          switch (code) {
            case "BIRTHDAY15" -> "BIRTHDAY";
            case "VIPGOLD15" -> "VIP";
            case "YOFASO10", "YOFASO15" -> "FIRST_ORDER";
            case "VTON5", "VTON100" -> "VTON";
            case "WALKIN100K" -> "WALK_IN";
            default -> "PUBLIC";
          };
      String usedOrderId =
          "BIRTHDAY15".equals(code) ? usedBirthdayThisYear.get(promoId) : usedOrderByPromo.get(promoId);
      boolean used = usedOrderId != null;
      boolean eligible = true;
      String ineligibleReason = null;

      if (used) {
        eligible = false;
        ineligibleReason =
            "BIRTHDAY15".equals(code)
                ? "Đã dùng ưu đãi sinh nhật năm nay (Đơn #" + usedOrderId + ")"
                : "Đã sử dụng ở đơn #" + usedOrderId;
      } else if (customerId == null || customerId.isBlank()) {
        if (personal) {
          eligible = false;
          ineligibleReason = isPos ? "Cần gán SĐT khách hàng (F2) để áp dụng" : "Cần đăng nhập để áp dụng";
        }
      } else {
        if ("BIRTHDAY15".equals(code)) {
          if (!isCustomerAccount) {
            eligible = false;
            ineligibleReason = "Chỉ áp dụng cho hội viên có tài khoản";
          } else if (!inBirthMonth) {
            eligible = false;
            ineligibleReason = "Chỉ áp dụng trong tháng sinh nhật";
          }
        } else if ("VIPGOLD15".equals(code)) {
          if (!Set.of("VANG", "KIM_CUONG").contains(tier.toUpperCase(Locale.ROOT))) {
            eligible = false;
            ineligibleReason = "Chỉ dành cho hội viên hạng Vàng & Kim Cương";
          }
        } else if ("YOFASO10".equals(code) || "YOFASO15".equals(code)) {
          if (hasPriorOrder) {
            eligible = false;
            ineligibleReason = "Chỉ áp dụng cho đơn hàng đầu tiên";
          }
        } else if ("VTON5".equals(code) || "VTON100".equals(code)) {
          if (isPos && !isCustomerAccount) {
            eligible = false;
            ineligibleReason = "Chỉ áp dụng cho tài khoản đã thử đồ AI VTON";
          } else if (!hasVtonSession) {
            eligible = false;
            ineligibleReason = "Cần có phiên thử đồ ảo AI VTON hợp lệ";
          }
        }
      }
      if (eligible && subtotal != null && subtotal.compareTo(minTotal) < 0) {
        BigDecimal shortfall = minTotal.subtract(subtotal).setScale(0, RoundingMode.HALF_UP);
        ineligibleReason = "Cần mua thêm " + shortfall + "đ để đạt đơn tối thiểu";
      }

      int qty = r.get("quantity") instanceof Number n ? n.intValue() : 0;
      int usedCount = r.get("usedCount") instanceof Number n ? n.intValue() : 0;
      int usedPercent = qty > 0 ? Math.min(100, (int) Math.round(usedCount * 100.0 / qty)) : 0;
      String usedOrderStatus =
          "BIRTHDAY15".equals(code) ? usedBirthdayStatusThisYear.get(promoId) : usedOrderStatusByPromo.get(promoId);
      boolean isOrderProcessing = used && !"HOAN_TAT".equalsIgnoreCase(usedOrderStatus);
      Map<String, Object> walletRow = walletByPromo.get(promoId);
      boolean collected = walletRow != null || used;
      String walletStatus =
          used ? (isOrderProcessing ? "CHUA_DUNG" : "DA_DUNG") : (collected ? "CHUA_DUNG" : null);

      item.remove("promotionId");
      item.put("usedPercent", usedPercent);
      item.put("collected", collected);
      item.put("collectedAt", walletRow != null ? walletRow.get("NgayThuThap") : null);
      item.put("walletStatus", walletStatus);
      item.put("isOrderProcessing", isOrderProcessing);
      item.put("audience", audience);
      item.put("requiresCustomer", personal);
      item.put("used", used);
      item.put("usedOrderId", usedOrderId);
      item.put("eligible", eligible);
      item.put("ineligibleReason", ineligibleReason);
      result.add(item);
    }
    return result;
  }

  /** Lưu voucher thật vào ví NguoiDung_KhuyenMai của khách hàng. */
  @Transactional
  public Map<String, Object> collectPromotion(String userId, String rawCode) {
    String code = rawCode == null ? "" : rawCode.trim().toUpperCase(Locale.ROOT);
    Problem.require(!code.isBlank(), 422, "PROMOTION_INVALID", "Mã khuyến mãi không hợp lệ.");
    var rows =
        db.rows(
            "SELECT MaKhuyenMai, MaPhieuGiamGia, SoLuongPhatHanh, SoLuongDaDung FROM KhuyenMai"
                + " WHERE UPPER(MaPhieuGiamGia)=? AND TrangThai='DANG_DIEN_RA'"
                + " AND NgayBatDau<=CURRENT_TIMESTAMP AND NgayKetThuc>=CURRENT_TIMESTAMP",
            code);
    Problem.require(!rows.isEmpty(), 404, "PROMOTION_NOT_FOUND", "Mã khuyến mãi không tồn tại hoặc đã hết hạn.");
    var promo = rows.getFirst();
    int qty = promo.get("SoLuongPhatHanh") instanceof Number n ? n.intValue() : 0;
    int usedCount = promo.get("SoLuongDaDung") instanceof Number n ? n.intValue() : 0;
    Problem.require(qty <= 0 || usedCount < qty, 409, "PROMOTION_EXHAUSTED", "Mã khuyến mãi đã hết lượt sử dụng.");
    String promoId = Db.text(promo, "MaKhuyenMai");
    String canonicalCode = Db.text(promo, "MaPhieuGiamGia");
    db.exec(
        "INSERT IGNORE INTO NguoiDung_KhuyenMai (MaNguoiDung, MaKhuyenMai, NgayThuThap, TrangThai)"
            + " VALUES (?, ?, CURRENT_TIMESTAMP, 'CHUA_DUNG')",
        userId,
        promoId);
    return Map.of("collected", true, "code", canonicalCode, "promotionId", promoId);
  }

  private QuoteInternal computeQuote(
      String customerId,
      Map<String, Integer> items,
      Map<String, BigDecimal> prices,
      Map<String, String> itemSessionHints,
      String rawVoucherCode,
      String requestSessionId,
      Integer requestedRedeemPoints,
      boolean useLoyaltyPoints,
      int availablePoints,
      boolean pos,
      boolean consume,
      String province) {
    BigDecimal subtotal = BigDecimal.ZERO;
    for (var e : items.entrySet()) {
      subtotal = subtotal.add(prices.get(e.getKey()).multiply(BigDecimal.valueOf(e.getValue())));
    }

    // 1. Resolve VTON session links and detect eligible VTON Combo (-5%) pairs
    var variantSessionMap = new HashMap<String, String>();
    var comboVariantSet = new LinkedHashSet<String>();
    String comboSessionId = null;
    BigDecimal comboEligibleSubtotal = BigDecimal.ZERO;
    var variantList = new ArrayList<>(items.keySet());

    // Query valid VTON pairs (PhienThuDoAo THANH_CONG + GoiYPhoiDo) owned by customer or matching explicit sessionId
    List<Map<String, Object>> candidatePairs = new ArrayList<>();
    if (variantList.size() >= 2) {
      if (customerId != null && !customerId.isBlank()) {
        candidatePairs.addAll(
            db.rows(
                "SELECT p.MaPhienThuDo AS sessionId, p.MaBienThe AS mainVariant, g.MaBienTheGoiY AS recVariant"
                    + " FROM PhienThuDoAo p JOIN GoiYPhoiDo g ON g.MaPhienThuDo = p.MaPhienThuDo"
                    + " WHERE p.MaNguoiDung = ? AND p.TrangThaiPhien = 'THANH_CONG'"
                    + " ORDER BY p.ThoiGianKhoiTao DESC",
                customerId));
      }
      if (requestSessionId != null && !requestSessionId.isBlank()) {
        candidatePairs.addAll(
            db.rows(
                "SELECT p.MaPhienThuDo AS sessionId, p.MaBienThe AS mainVariant, g.MaBienTheGoiY AS recVariant"
                    + " FROM PhienThuDoAo p JOIN GoiYPhoiDo g ON g.MaPhienThuDo = p.MaPhienThuDo"
                    + " WHERE p.MaPhienThuDo = ? AND p.TrangThaiPhien = 'THANH_CONG'",
                requestSessionId.trim()));
      }
    }
    for (var pair : candidatePairs) {
      String mainV = Db.text(pair, "mainVariant");
      String recV = Db.text(pair, "recVariant");
      String sid = Db.text(pair, "sessionId");
      if (!mainV.equals(recV)
          && items.containsKey(mainV)
          && items.containsKey(recV)
          && !comboVariantSet.contains(mainV)
          && !comboVariantSet.contains(recV)) {
        int pairQty = Math.min(items.get(mainV), items.get(recV));
        BigDecimal pairTotal =
            prices.get(mainV).add(prices.get(recV)).multiply(BigDecimal.valueOf(pairQty));
        comboEligibleSubtotal = comboEligibleSubtotal.add(pairTotal);
        comboVariantSet.add(mainV);
        comboVariantSet.add(recV);
        if (comboSessionId == null) comboSessionId = sid;
        variantSessionMap.putIfAbsent(mainV, sid);
        variantSessionMap.putIfAbsent(recV, sid);
      }
    }

    // Attach explicit or historical VTON session IDs to remaining lines for analytics attribution
    for (String vid : variantList) {
      if (variantSessionMap.containsKey(vid)) continue;
      String hint = itemSessionHints.get(vid);
      if (hint == null || hint.isBlank()) hint = requestSessionId;
      if (hint != null && !hint.isBlank()) {
        long exists = db.count("SELECT COUNT(*) FROM PhienThuDoAo WHERE MaPhienThuDo=?", hint.trim());
        if (exists > 0) {
          variantSessionMap.put(vid, hint.trim());
          continue;
        }
      }
      if (customerId != null && !customerId.isBlank()) {
        var recent =
            db.rows(
                "SELECT MaPhienThuDo FROM PhienThuDoAo WHERE MaNguoiDung=? AND MaBienThe=? AND TrangThaiPhien='THANH_CONG' ORDER BY ThoiGianKhoiTao DESC LIMIT 1",
                customerId,
                vid);
        if (!recent.isEmpty()) {
          variantSessionMap.put(vid, Db.text(recent.getFirst(), "MaPhienThuDo"));
        }
      }
    }

    BigDecimal comboDiscount =
        comboEligibleSubtotal.compareTo(BigDecimal.ZERO) > 0
            ? comboEligibleSubtotal.multiply(BigDecimal.valueOf(5)).divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP)
            : BigDecimal.ZERO;
    BigDecimal subtotalAfterCombo = subtotal.subtract(comboDiscount).max(BigDecimal.ZERO);

    // 2. Apply Voucher on (subtotal - comboDiscount) per business rule
    BigDecimal voucherDiscount = BigDecimal.ZERO;
    String promotionId = null;
    String voucherCode = null;
    String voucherName = null;
    String voucherType = null;
    String voucherWarning = null;
    boolean freeShipVoucher = false;

    String cleanCode = rawVoucherCode == null ? "" : rawVoucherCode.trim();
    if (!cleanCode.isBlank()) {
      boolean isBirthdayVoucher = "BIRTHDAY15".equalsIgnoreCase(cleanCode);
      boolean blockedByEligibility = false;
      if (isBirthdayVoucher) {
        if (customerId == null || customerId.isBlank()) {
          blockedByEligibility = true;
          if (consume) throw new Problem(422, "BIRTHDAY_CUSTOMER_REQUIRED", "Cần gắn khách hàng hội viên để dùng mã sinh nhật BIRTHDAY15.");
          voucherWarning = "Cần đăng nhập hoặc gắn hội viên để sử dụng mã BIRTHDAY15.";
        } else {
          long hasCustomerRole =
              db.count(
                  "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro vt ON vt.MaVaiTro=nv.MaVaiTro"
                      + " WHERE nv.MaNguoiDung=? AND vt.TenVaiTro='ROLE_CUSTOMER'",
                  customerId);
          if (hasCustomerRole == 0) {
            blockedByEligibility = true;
            if (consume) throw new Problem(403, "BIRTHDAY_CUSTOMER_ONLY", "Ưu đãi sinh nhật BIRTHDAY15 chỉ áp dụng cho khách hàng có tài khoản thành viên.");
            voucherWarning = "Mã BIRTHDAY15 chỉ áp dụng cho khách hàng có tài khoản thành viên.";
          } else {
            var dobRows = db.rows("SELECT NgaySinh FROM NguoiDung WHERE MaNguoiDung=?", customerId);
            boolean inBirthMonth = false;
            if (!dobRows.isEmpty() && dobRows.getFirst().get("NgaySinh") != null) {
              Object rawDob = dobRows.getFirst().get("NgaySinh");
              try {
                java.time.LocalDate dob =
                    rawDob instanceof java.sql.Date sd
                        ? sd.toLocalDate()
                        : java.time.LocalDate.parse(rawDob.toString().substring(0, 10));
                inBirthMonth = dob.getMonthValue() == java.time.LocalDate.now().getMonthValue();
              } catch (Exception ignored) {}
            }
            if (!inBirthMonth) {
              blockedByEligibility = true;
              if (consume) throw new Problem(422, "BIRTHDAY_NOT_IN_MONTH", "Mã BIRTHDAY15 chỉ áp dụng trong suốt tháng sinh nhật của khách hàng.");
              voucherWarning = "Mã BIRTHDAY15 chỉ áp dụng trong tháng sinh nhật của bạn.";
            }
          }
        }
      }

      String upperCode = cleanCode.toUpperCase(Locale.ROOT);
      if (!blockedByEligibility && PERSONAL_VOUCHER_CODES.contains(upperCode) && (customerId == null || customerId.isBlank())) {
        blockedByEligibility = true;
        if (consume) {
          throw new Problem(422, "CUSTOMER_REQUIRED_FOR_VOUCHER", "Mã " + upperCode + " yêu cầu gán khách hàng (nhập SĐT F2 hoặc đăng nhập) trước khi áp dụng.");
        }
        voucherWarning = "Mã " + upperCode + " yêu cầu gán SĐT khách hàng trước khi áp dụng.";
      }
      if (!blockedByEligibility && "VIPGOLD15".equals(upperCode)) {
        var tierRows = db.rows("SELECT HangThanhVien FROM NguoiDung WHERE MaNguoiDung=?", customerId);
        String tier = tierRows.isEmpty() ? "DONG" : Db.text(tierRows.getFirst(), "HangThanhVien").toUpperCase(Locale.ROOT);
        if (!Set.of("VANG", "KIM_CUONG").contains(tier)) {
          blockedByEligibility = true;
          if (consume) throw new Problem(422, "VOUCHER_TIER_REQUIRED", "Mã VIPGOLD15 chỉ dành cho hội viên hạng Vàng & Kim Cương.");
          voucherWarning = "Mã VIPGOLD15 chỉ dành cho hội viên hạng Vàng & Kim Cương.";
        }
      }
      if (!blockedByEligibility && ("YOFASO10".equals(upperCode) || "YOFASO15".equals(upperCode))) {
        long priorOrders =
            db.count(
                "SELECT COUNT(*) FROM DonHang WHERE MaNguoiDung=? AND" + VOUCHER_HOLDING_ORDER_CLAUSE,
                customerId);
        if (priorOrders > 0) {
          blockedByEligibility = true;
          if (consume) throw new Problem(422, "VOUCHER_FIRST_ORDER_ONLY", "Mã " + upperCode + " chỉ áp dụng cho đơn hàng đầu tiên.");
          voucherWarning = "Mã " + upperCode + " chỉ áp dụng cho đơn hàng đầu tiên.";
        }
      }
      if (!blockedByEligibility && ("VTON5".equals(upperCode) || "VTON100".equals(upperCode))) {
        boolean hasVton =
            (requestSessionId != null && !requestSessionId.isBlank())
                || !itemSessionHints.isEmpty()
                || db.count(
                        "SELECT COUNT(*) FROM PhienThuDoAo WHERE MaNguoiDung=? AND TrangThaiPhien='THANH_CONG'",
                        customerId)
                    > 0;
        if (!hasVton) {
          blockedByEligibility = true;
          if (consume) throw new Problem(422, "VOUCHER_VTON_REQUIRED", "Mã " + upperCode + " chỉ áp dụng cho khách hàng đã trải nghiệm thử đồ ảo AI VTON.");
          voucherWarning = "Mã " + upperCode + " yêu cầu phiên thử đồ ảo AI VTON hợp lệ.";
        }
      }

      boolean alreadyUsed = false;
      if (!blockedByEligibility && customerId != null && !customerId.isBlank()) {
        long usedInOtherOrder = isBirthdayVoucher
            ? db.count(
                "SELECT COUNT(*) FROM DonHang WHERE MaNguoiDung=?"
                    + " AND MaKhuyenMai=(SELECT MaKhuyenMai FROM KhuyenMai WHERE MaPhieuGiamGia=?)"
                    + " AND YEAR(NgayTao)=YEAR(CURRENT_DATE)"
                    + " AND" + VOUCHER_HOLDING_ORDER_CLAUSE,
                customerId,
                cleanCode)
            : db.count(
                "SELECT COUNT(*) FROM DonHang WHERE MaNguoiDung=?"
                    + " AND MaKhuyenMai=(SELECT MaKhuyenMai FROM KhuyenMai WHERE MaPhieuGiamGia=?)"
                    + " AND" + VOUCHER_HOLDING_ORDER_CLAUSE,
                customerId,
                cleanCode);
        alreadyUsed = usedInOtherOrder > 0;
        if (consume) {
          Problem.require(
              !alreadyUsed,
              409,
              "VOUCHER_ALREADY_USED",
              isBirthdayVoucher
                  ? "Bạn đã sử dụng ưu đãi sinh nhật BIRTHDAY15 trong năm nay rồi."
                  : "Bạn đã sử dụng mã voucher này trong một đơn hàng trước đó.");
        }
      }
      if (blockedByEligibility) {
        // voucherWarning already set for quote mode
      } else if (alreadyUsed) {
        voucherWarning =
            isBirthdayVoucher
                ? "Bạn đã sử dụng ưu đãi sinh nhật BIRTHDAY15 trong năm nay rồi."
                : "Bạn đã sử dụng mã " + cleanCode + " trong đơn hàng trước đó.";
      } else {
        var promoRows =
            db.rows(
                "SELECT * FROM KhuyenMai WHERE MaPhieuGiamGia=? AND TrangThai='DANG_DIEN_RA' AND"
                    + " NgayBatDau<=CURRENT_TIMESTAMP AND NgayKetThuc>=CURRENT_TIMESTAMP"
                    + (consume ? " FOR UPDATE" : ""),
                cleanCode);
        if (promoRows.isEmpty()) {
          if (consume) {
            throw new Problem(404, "NOT_FOUND", "Mã voucher không tồn tại hoặc đã hết hạn.");
          }
          voucherWarning = "Mã voucher " + cleanCode + " không hợp lệ hoặc đã hết hạn.";
        } else {
          var p = promoRows.getFirst();
          int used = ((Number) p.get("SoLuongDaDung")).intValue();
          int issued = ((Number) p.get("SoLuongPhatHanh")).intValue();
          BigDecimal minTotal = Db.money(p, "GiaTriDonHangToiThieu");
          boolean eligible = used < issued && subtotalAfterCombo.compareTo(minTotal) >= 0;
          if (!eligible) {
            if (consume) {
              throw new Problem(409, "VOUCHER_UNAVAILABLE", "Voucher hết lượt hoặc chưa đạt đơn tối thiểu.");
            }
            voucherWarning =
                used >= issued
                    ? "Voucher " + cleanCode + " đã hết lượt sử dụng."
                    : "Đơn sau ưu đãi combo cần đạt tối thiểu " + minTotal.setScale(0, RoundingMode.HALF_UP) + "đ để áp dụng " + cleanCode + ".";
          } else {
            voucherCode = Db.text(p, "MaPhieuGiamGia");
            voucherName = Db.text(p, "TenChuongTrinh");
            voucherType = Db.text(p, "LoaiGiamGia");
            promotionId = Db.text(p, "MaKhuyenMai");
            BigDecimal value = Db.money(p, "GiaTriGiam");
            if ("MIEN_PHI_VAN_CHUYEN".equals(voucherType)) {
              freeShipVoucher = true;
            } else {
              BigDecimal amount =
                  switch (voucherType) {
                    case "PHAN_TRAM" ->
                        subtotalAfterCombo.multiply(value).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
                    case "TIEN_MAT_TRUC_TIEP" -> value;
                    default -> BigDecimal.ZERO;
                  };
              if (p.get("GiamToiDa") != null) amount = amount.min(Db.money(p, "GiamToiDa"));
              voucherDiscount = amount.min(subtotalAfterCombo);
            }
            if (consume) {
              db.exec("UPDATE KhuyenMai SET SoLuongDaDung=SoLuongDaDung+1 WHERE MaKhuyenMai=?", promotionId);
            }
          }
        }
      }
    }

    // 3. Loyalty points redemption on remaining goods subtotal (multiples of 10 pts = 1,000đ, max 500 pts = 50,000đ, never applied to shipping)
    BigDecimal subtotalAfterVoucher = subtotalAfterCombo.subtract(voucherDiscount).max(BigDecimal.ZERO);
    int safeAvailable = customerId == null || customerId.isBlank() ? 0 : Math.max(0, availablePoints);
    int maxRedeemable = maxRedeemablePoints(safeAvailable, subtotalAfterVoucher);
    int redeemedPoints =
        resolveRedeemedPoints(
            safeAvailable, subtotalAfterVoucher, requestedRedeemPoints, useLoyaltyPoints, consume);
    BigDecimal pointsDiscount = BigDecimal.valueOf((long) redeemedPoints * LOYALTY_VND_PER_POINT);

    // 4. Shipping fee calculation (3-zone matrix from Da Nang; freeship threshold uses original subtotal)
    ShippingZone zone = pos ? new ShippingZone(BigDecimal.ZERO, "POS_TAI_QUAY", "Mua trực tiếp tại quầy") : resolveShippingZone(province);
    BigDecimal baseShippingFee = pos ? BigDecimal.ZERO : zone.fee();
    BigDecimal shippingFee = BigDecimal.ZERO;
    String shippingFreeReason = null;
    if (!pos && subtotal.compareTo(BigDecimal.ZERO) > 0) {
      if (freeShipVoucher) {
        shippingFee = BigDecimal.ZERO;
        shippingFreeReason = "Voucher " + voucherCode;
      } else if (subtotal.compareTo(FREE_SHIP_THRESHOLD) >= 0) {
        shippingFee = BigDecimal.ZERO;
        shippingFreeReason = "Miễn phí vận chuyển đơn từ 1.000.000đ";
      } else {
        shippingFee = baseShippingFee;
      }
    }

    // 5. Discount breakdown list
    var discountDetails = new ArrayList<Map<String, Object>>();
    if (comboDiscount.compareTo(BigDecimal.ZERO) > 0) {
      discountDetails.add(
          Map.of(
              "code", "COMBO_VTON_5",
              "label", "Ưu đãi Combo phối đồ AI VTON (-5%)",
              "kind", "COMBO_VTON",
              "amount", comboDiscount));
    }
    if (voucherDiscount.compareTo(BigDecimal.ZERO) > 0 && voucherCode != null) {
      discountDetails.add(
          Map.of(
              "code", voucherCode,
              "label", voucherName != null && !voucherName.isBlank() ? voucherName : "Voucher " + voucherCode,
              "kind", "VOUCHER",
              "amount", voucherDiscount));
    }
    if (redeemedPoints > 0 && pointsDiscount.compareTo(BigDecimal.ZERO) > 0) {
      discountDetails.add(
          Map.of(
              "code", "LOYALTY_POINTS",
              "label", "Đổi " + redeemedPoints + " điểm thưởng",
              "kind", "LOYALTY_POINTS",
              "points", redeemedPoints,
              "amount", pointsDiscount));
    }
    if (freeShipVoucher && !pos && subtotal.compareTo(BigDecimal.ZERO) > 0 && subtotal.compareTo(FREE_SHIP_THRESHOLD) < 0) {
      discountDetails.add(
          Map.of(
              "code", voucherCode,
              "label", "Miễn phí vận chuyển (" + voucherCode + ")",
              "kind", "SHIPPING",
              "amount", baseShippingFee));
    }

    BigDecimal totalDiscount = comboDiscount.add(voucherDiscount).add(pointsDiscount);
    BigDecimal total = subtotal.subtract(totalDiscount).add(shippingFee).max(BigDecimal.ZERO);
    boolean vietQrAllowed =
        total.compareTo(BigDecimal.ZERO) == 0 || total.compareTo(VIETQR_MIN_AMOUNT) >= 0;

    return new QuoteInternal(
        subtotal,
        comboDiscount,
        new ArrayList<>(comboVariantSet),
        comboSessionId,
        voucherDiscount,
        voucherCode,
        voucherName,
        voucherType,
        promotionId,
        safeAvailable,
        maxRedeemable,
        redeemedPoints,
        pointsDiscount,
        totalDiscount,
        baseShippingFee,
        shippingFee,
        zone.zoneCode(),
        zone.zoneLabel(),
        shippingFreeReason,
        total,
        vietQrAllowed,
        discountDetails,
        variantSessionMap,
        voucherWarning);
  }

  private void markSuggestionsPurchased(String customerId, String orderId, String fallbackSessionId) {
    if (customerId != null && !customerId.isBlank()) {
      db.exec(
          "UPDATE GoiYPhoiDo SET TrangThaiTuongTac='DA_MUA'"
              + " WHERE TrangThaiTuongTac <> 'DA_MUA'"
              + " AND MaBienTheGoiY IN (SELECT MaBienThe FROM ChiTietDonHang WHERE MaDonHang=?)"
              + " AND MaPhienThuDo IN (SELECT MaPhienThuDo FROM PhienThuDoAo WHERE MaNguoiDung=?)",
          orderId,
          customerId);
    } else if (fallbackSessionId != null && !fallbackSessionId.isBlank()) {
      db.exec(
          "UPDATE GoiYPhoiDo SET TrangThaiTuongTac='DA_MUA'"
              + " WHERE TrangThaiTuongTac <> 'DA_MUA'"
              + " AND MaPhienThuDo=?"
              + " AND MaBienTheGoiY IN (SELECT MaBienThe FROM ChiTietDonHang WHERE MaDonHang=?)",
          fallbackSessionId.trim(),
          orderId);
    }
  }

  /** Tính voucher theo giá server; khi consume khóa voucher để không dùng quá số lượng. */
  public Map<String, Object> discount(String code, BigDecimal subtotal, boolean consume) {
    Map<String, Object> result = new HashMap<>();
    result.put("discount", BigDecimal.ZERO);
    result.put("promotionId", null);
    if (code == null || code.isBlank()) return result;
    var p =
        db.one(
            "SELECT * FROM KhuyenMai WHERE MaPhieuGiamGia=? AND TrangThai='DANG_DIEN_RA' AND"
                + " NgayBatDau<=CURRENT_TIMESTAMP AND NgayKetThuc>=CURRENT_TIMESTAMP"
                + (consume ? " FOR UPDATE" : ""),
            code);
    Problem.require(
        ((Number) p.get("SoLuongDaDung")).intValue()
                < ((Number) p.get("SoLuongPhatHanh")).intValue()
            && subtotal.compareTo(Db.money(p, "GiaTriDonHangToiThieu")) >= 0,
        409,
        "VOUCHER_UNAVAILABLE",
        "Voucher hết lượt hoặc chưa đạt đơn tối thiểu.");
    BigDecimal value = Db.money(p, "GiaTriGiam");
    BigDecimal amount =
        switch (Db.text(p, "LoaiGiamGia")) {
          case "PHAN_TRAM" ->
              subtotal.multiply(value).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
          case "TIEN_MAT_TRUC_TIEP" -> value;
          default -> BigDecimal.ZERO;
        };
    if (p.get("GiamToiDa") != null) amount = amount.min(Db.money(p, "GiamToiDa"));
    result.put("discount", amount.min(subtotal));
    result.put("promotionId", p.get("MaKhuyenMai"));
    if (consume)
      db.exec(
          "UPDATE KhuyenMai SET SoLuongDaDung=SoLuongDaDung+1 WHERE MaKhuyenMai=?",
          p.get("MaKhuyenMai"));
    return result;
  }

  /** Hủy/nhận hoàn chỉ hoàn tồn một lần vì trạng thái đơn được khóa. */
  @Transactional
  public Map<String, Object> cancel(String id, String actor, boolean customer, boolean returned) {
    return cancel(id, actor, customer, returned, true, null, null);
  }

  /** Hủy/nhận hoàn có tùy chọn phục hồi tồn kho khả dụng hay phân loại hàng lỗi. */
  @Transactional
  public Map<String, Object> cancel(
      String id, String actor, boolean customer, boolean returned, boolean restock) {
    return cancel(id, actor, customer, returned, restock, null, null);
  }

  /** Hủy/nhận hoàn đầy đủ: lưu lý do, kiểm soát thời hạn đổi trả 7 ngày và tự ghi phiếu chi hoàn tiền mặt vào ca POS đang mở. */
  @Transactional
  public Map<String, Object> cancel(
      String id,
      String actor,
      boolean customer,
      boolean returned,
      boolean restock,
      String reason,
      String refundMethod) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    String state = Db.text(o, "TrangThaiDonHang");
    String target = returned ? "TRA_HANG" : "DA_HUY";
    if (customer)
      Problem.require(actor.equals(o.get("MaNguoiDung")), 404, "NOT_FOUND", "Không có đơn hàng.");
    if (state.equals(target) && (!returned || db.count(
        "SELECT COUNT(*) FROM BienDongKho WHERE MaThamChieu=? AND (LoaiBienDong='NHAP_KHO_HANG_HOAN'"
            + " OR GhiChu='Hàng hoàn lỗi - chuyển kho chờ thanh lý')"
            + " AND COALESCE(GhiChu,'') <> 'Hủy giữ tồn'", id) > 0)) return detail(id);
    Problem.require(
        returned
            ? Set.of("TRA_HANG", "HOAN_TAT").contains(state)
            : (customer
                ? state.equals("CHO_XAC_NHAN")
                : Set.of("CHO_XAC_NHAN", "DANG_DONG_GOI").contains(state)),
        409,
        "ORDER_STATE_INVALID",
        "Không thể hủy/nhận hoàn ở trạng thái này.");
    String cleanReason = reason == null ? "" : reason.trim();
    if (returned && "HOAN_TAT".equals(state)) {
      long canReturnCompleted =
          db.count(
              "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro"
                  + " WHERE nv.MaNguoiDung=? AND v.TenVaiTro IN ('ROLE_SHOP_ADMIN','ROLE_STAFF_CASHIER')",
              actor);
      Problem.require(
          canReturnCompleted > 0,
          403,
          "RETURN_REQUIRES_APPROVAL",
          "Đơn đã giao hoàn tất cần Chủ shop hoặc Thu ngân quầy duyệt đổi trả trước khi kho nhận hoàn.");
      boolean isAdmin =
          db.count(
                  "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro"
                      + " WHERE nv.MaNguoiDung=? AND v.TenVaiTro='ROLE_SHOP_ADMIN'",
                  actor)
              > 0;
      long daysSince = daysSinceCompleted(o);
      if (daysSince > RETURN_WINDOW_DAYS) {
        Problem.require(
            isAdmin && !cleanReason.isBlank(),
            422,
            "RETURN_WINDOW_EXPIRED",
            "Đơn hàng đã quá thời hạn đổi trả " + RETURN_WINDOW_DAYS + " ngày (" + daysSince + " ngày). Chỉ Chủ shop mới được phê duyệt ngoại lệ kèm lý do.");
      }
      if (o.get("MaQuyetToan") != null) {
        var qtRows = db.rows("SELECT TrangThai FROM QuyetToanCOD WHERE MaQuyetToan=?", o.get("MaQuyetToan"));
        if (!qtRows.isEmpty() && "DA_QUYET_TOAN".equals(Db.text(qtRows.getFirst(), "TrangThai"))) {
          Problem.require(
              isAdmin,
              403,
              "SETTLED_COD_RETURN_ADMIN_ONLY",
              "Đơn COD này đã quyết toán tiền với thủ quỹ. Chỉ Chủ shop (Admin) được phép xác nhận hoàn trả để đối soát hoàn tiền.");
        }
      }
    }
    if (restock) {
      for (var line :
          db.rows(
              "SELECT MaBienThe,SoLuong FROM ChiTietDonHang WHERE MaDonHang=? ORDER BY MaBienThe",
              id))
        stock.move(
            Db.text(line, "MaBienThe"),
            ((Number) line.get("SoLuong")).intValue(),
            "NHAP_KHO_HANG_HOAN",
            id,
            actor,
            returned ? "Đã nhận hàng hoàn vật lý" : "Hủy giữ tồn");
    } else {
      for (var line :
          db.rows(
              "SELECT c.MaBienThe,c.SoLuong FROM ChiTietDonHang c WHERE c.MaDonHang=? ORDER BY c.MaBienThe",
              id)) {
        String variantId = Db.text(line, "MaBienThe");
        int qty = ((Number) line.get("SoLuong")).intValue();
        stock.move(
            variantId,
            0,
            "NHAP_KHO_HANG_HOAN",
            id,
            actor,
            "Hàng hoàn lỗi - chuyển kho chờ thanh lý");
        db.exec(
            "INSERT IGNORE INTO KhoHangLoi(MaHangLoi,MaDonHang,MaBienThe,SoLuong,TrangThaiXuLy,GhiChu,MaNguoiGhiNhan)"
                + " VALUES(?,?,?,?,'CHO_XU_LY_LOI','Hàng hoàn lỗi - chuyển kho chờ thanh lý',?)",
            db.nextId("HL"),
            id,
            variantId,
            Math.max(1, qty),
            actor);
      }
    }
    String nextNote = Db.text(o, "GhiChuDonHang");
    if (!cleanReason.isBlank()) {
      String tag = returned ? "[Trả hàng: " + cleanReason + "]" : "[Lý do hủy: " + cleanReason + "]";
      nextNote = nextNote.isBlank() ? tag : (nextNote + " | " + tag);
      if (nextNote.length() > 255) nextNote = nextNote.substring(0, 255);
    }
    db.exec(
        "UPDATE DonHang SET TrangThaiDonHang=?,SoTienThuHo=0,GhiChuDonHang=? WHERE MaDonHang=?",
        target,
        nextNote.isBlank() ? null : nextNote,
        id);
    if (returned && "HOAN_TAT".equals(state) && actor != null && !actor.isBlank()) {
      String pm = Db.text(o, "PhuongThucThanhToan");
      boolean wantCashRefund =
          "TIEN_MAT".equalsIgnoreCase(refundMethod)
              || (refundMethod == null
                  && Set.of("TIEN_MAT_TAI_QUAY", "COD_TIEN_MAT_KHI_NHAN").contains(pm));
      if (wantCashRefund) {
        var openShifts =
            db.rows(
                "SELECT MaCaLamViec FROM CaLamViecThuNgan WHERE MaThuNgan=? AND TrangThaiCa='DANG_MO' ORDER BY ThoiGianMoCa DESC LIMIT 1",
                actor);
        if (!openShifts.isEmpty()) {
          String openShiftId = Db.text(openShifts.getFirst(), "MaCaLamViec");
          long existingRefundSlip =
              db.count(
                  "SELECT COUNT(*) FROM PhieuThuChiCa WHERE MaDonHangLienQuan=? AND HangMuc='HOAN_TIEN_TRA_HANG'",
                  id);
          if (existingRefundSlip == 0) {
            var amtRow =
                db.rows(
                    "SELECT GREATEST(0, COALESCE((SELECT SUM(c.SoLuong * c.DonGiaLucDatHang) FROM ChiTietDonHang c WHERE c.MaDonHang=d.MaDonHang), 0)"
                        + " + d.PhiVanChuyen - d.TienGiamGia) AS refundAmt FROM DonHang d WHERE d.MaDonHang=?",
                    id);
            BigDecimal refundAmt = amtRow.isEmpty() ? BigDecimal.ZERO : Db.money(amtRow.getFirst(), "refundAmt");
            if (refundAmt.compareTo(BigDecimal.ZERO) > 0) {
              String slipNote =
                  "Hoàn tiền mặt trả hàng đơn #" + id + (cleanReason.isBlank() ? "" : " (" + cleanReason + ")");
              if (slipNote.length() > 255) slipNote = slipNote.substring(0, 255);
              db.exec(
                  "INSERT INTO PhieuThuChiCa(MaPhieuThuChi,MaCaLamViec,LoaiPhieu,HangMuc,SoTien,MaDonHangLienQuan,LyDo,MaNguoiTao)"
                      + " VALUES(?,?,'CHI','HOAN_TIEN_TRA_HANG',?,?,?,?)",
                  db.nextId("TC"),
                  openShiftId,
                  refundAmt,
                  id,
                  slipNote,
                  actor);
            }
          }
        }
      }
    }
    int pointShortfall = 0;
    if (o.get("MaNguoiDung") != null) {
      String ownerId = Db.text(o, "MaNguoiDung");
      if (returned && "HOAN_TAT".equals(state)) {
        pointShortfall = settleCompletedOrderReturnLoyalty(ownerId, id);
      } else {
        refundRedeemedPoints(
            ownerId,
            id,
            returned
                ? "Hoàn điểm đổi do trả hàng đơn #" + id
                : (actor == null
                    ? "Hoàn điểm đổi do hết hạn thanh toán VietQR đơn #" + id
                    : "Hoàn điểm đổi do hủy đơn #" + id));
      }
    }
    if (o.get("MaKhuyenMai") != null)
      db.exec(
          "UPDATE KhuyenMai SET SoLuongDaDung=GREATEST(0,SoLuongDaDung-1) WHERE MaKhuyenMai=?",
          o.get("MaKhuyenMai"));
    db.exec("UPDATE NguoiDung_KhuyenMai SET TrangThai='CHUA_DUNG', MaDonHangDaDung=NULL, NgaySuDung=NULL WHERE MaDonHangDaDung=?", id);
    // Hoàn hàng đã thanh toán vẫn cần đối soát tiền; không tự ghi DA_HOAN_TIEN.
    db.audit(actor, returned ? "ORDER_RETURN_RECEIVED" : "ORDER_CANCEL", id);
    if (o.get("MaNguoiDung") != null) {
      String custMsg = returned
          ? "Kho đã tiếp nhận kiện hàng hoàn trả cho đơn #" + id + "."
          : (actor == null
              ? "Đơn hàng #" + id + " đã tự động hủy do quá thời hạn thanh toán VietQR 15 phút."
              : (customer
                  ? "Đơn hàng #" + id + " đã được hủy theo yêu cầu của bạn."
                  : "Đơn hàng #" + id + " đã được cửa hàng hủy."));
      notice(Db.text(o, "MaNguoiDung"), id, custMsg);
    }
    if (returned) {
      notifyRole(
          "ROLE_SHOP_ADMIN",
          "Đã nhận hàng hoàn đơn #" + id,
          "Kho đã tiếp nhận kiện hàng hoàn của đơn #" + id + (restock ? " và hoàn lại tồn kho." : " (phân loại hàng lỗi).")
              + (pointShortfall > 0 ? " Lưu ý: khách đã tiêu trước " + pointShortfall + " điểm nhận từ đơn này." : ""),
          "DON_HANG",
          "/admin/dashboard?tab=operations&order=" + id);
    } else if (customer) {
      notifyRole(
          "ROLE_STAFF_WAREHOUSE",
          "Khách hủy đơn #" + id,
          "Khách hàng vừa hủy đơn #" + id + ". Đã tự động hoàn giữ tồn kho.",
          "DON_HANG",
          "/warehouse/fulfillment?tab=pick");
      notifyRole(
          "ROLE_SHOP_ADMIN",
          "Khách hủy đơn #" + id,
          "Khách hàng vừa hủy đơn online #" + id + ".",
          "DON_HANG",
          "/admin/dashboard?tab=operations&order=" + id);
    }
    var out = detail(id);
    if (pointShortfall > 0) {
      out.put("pointShortfall", pointShortfall);
    }
    return out;
  }

  /** Tính số ngày kể từ thời điểm đơn hoàn tất (dùng kiểm tra cửa sổ đổi trả 7 ngày). */
  public static long daysSinceCompleted(Map<String, Object> orderRow) {
    Object ref = orderRow.get("ThoiGianThanhToan");
    if (ref == null) ref = orderRow.get("NgayCapNhat");
    if (ref == null) ref = orderRow.get("NgayTao");
    if (ref == null) return 0L;
    try {
      java.time.LocalDateTime dt;
      if (ref instanceof java.sql.Timestamp ts) {
        dt = ts.toLocalDateTime();
      } else if (ref instanceof java.time.LocalDateTime ldt) {
        dt = ldt;
      } else {
        String s = ref.toString().trim().replace(' ', 'T');
        if (s.length() >= 19) s = s.substring(0, 19);
        dt = java.time.LocalDateTime.parse(s);
      }
      return Math.max(0L, java.time.Duration.between(dt, java.time.LocalDateTime.now()).toDays());
    } catch (Exception ignored) {
      return 0L;
    }
  }

  /** Khách gửi yêu cầu đổi/trả hàng trên Mobile trong vòng 7 ngày kể từ khi hoàn tất. */
  @Transactional
  public Map<String, Object> requestReturn(String id, String customerId, String reason, String returnMethod) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    Problem.require(customerId.equals(o.get("MaNguoiDung")), 404, "NOT_FOUND", "Không có đơn hàng.");
    Problem.require(
        "HOAN_TAT".equals(Db.text(o, "TrangThaiDonHang")),
        409,
        "ORDER_STATE_INVALID",
        "Chỉ có thể gửi yêu cầu đổi/trả cho đơn hàng đã hoàn tất.");
    long days = daysSinceCompleted(o);
    Problem.require(
        days <= RETURN_WINDOW_DAYS,
        422,
        "RETURN_WINDOW_EXPIRED",
        "Đơn hàng đã quá thời hạn đổi trả " + RETURN_WINDOW_DAYS + " ngày kể từ khi nhận hàng.");
    String cleanReason = reason == null ? "" : reason.trim();
    Problem.require(!cleanReason.isBlank(), 422, "REASON_REQUIRED", "Vui lòng nhập lý do đổi/trả hàng.");
    String method = "WAREHOUSE".equalsIgnoreCase(returnMethod) ? "WAREHOUSE" : "SHOWROOM";
    String methodLabel = "SHOWROOM".equals(method) ? "Mang ra Showroom 162 Lê Duẩn" : "Gửi hoàn về kho";
    String prev = Db.text(o, "GhiChuDonHang");
    String marker = "[Yêu cầu đổi/trả - " + methodLabel + ": " + cleanReason + "]";
    String combined = prev.isBlank() ? marker : (prev + " | " + marker);
    if (combined.length() > 255) combined = combined.substring(0, 255);
    db.exec("UPDATE DonHang SET GhiChuDonHang=? WHERE MaDonHang=?", combined, id);
    db.audit(customerId, "ORDER_RETURN_REQUEST", id);
    notifyRole(
        "ROLE_SHOP_ADMIN",
        "Yêu cầu đổi/trả đơn #" + id,
        "Khách hàng gửi yêu cầu đổi/trả (" + methodLabel + "): " + cleanReason,
        "DON_HANG",
        "/admin/dashboard?tab=operations&order=" + id);
    notifyRole(
        "ROLE_STAFF_CASHIER",
        "Khách hẹn đổi/trả đơn #" + id,
        "Đơn #" + id + " (" + methodLabel + "): " + cleanReason,
        "DON_HANG",
        "/pos/terminal");
    notifyRole(
        "ROLE_STAFF_WAREHOUSE",
        "Yêu cầu đổi/trả đơn #" + id,
        "Đơn #" + id + " (" + methodLabel + "): " + cleanReason,
        "DON_HANG",
        "/warehouse/fulfillment?tab=handover");
    return Map.of(
        "requested", true,
        "orderId", id,
        "returnMethod", method,
        "reason", cleanReason,
        "deadlineDays", RETURN_WINDOW_DAYS);
  }

  /** Ghi nhận giao hàng thất bại, tăng số lần giao và tự động chuyển hoàn nếu đủ 3 lần hoặc khách từ chối; hoàn điểm đổi nếu chuyển hoàn. */
  @Transactional
  public Map<String, Object> deliveryFailed(String id, String actor, String reason, String note) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    Problem.require(!o.isEmpty(), 404, "NOT_FOUND", "Không tìm thấy đơn hàng.");
    String state = Db.text(o, "TrangThaiDonHang");
    boolean isAdmin = db.count(
        "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=? AND v.TenVaiTro='ROLE_SHOP_ADMIN'",
        actor) > 0;
    boolean isWarehouseOn3pl =
        o.get("MaDonViVanChuyen") != null
            && db.count(
                    "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=? AND v.TenVaiTro='ROLE_STAFF_WAREHOUSE'",
                    actor)
                > 0;
    Problem.require(
        (isAdmin || isWarehouseOn3pl || actor.equals(o.get("MaNguoiGiaoHang"))) && state.equals("DANG_GIAO_HANG"),
        409,
        "ORDER_STATE_INVALID",
        "Không phải đơn bạn đang giao.");
    int soLanGiao = ((Number) o.getOrDefault("SoLanGiao", 0)).intValue();
    String normReason = reason == null ? "" : reason.trim().toUpperCase(Locale.ROOT);
    boolean isCarrierReturn = o.get("MaDonViVanChuyen") != null;
    boolean shouldReturn =
        soLanGiao >= 3
            || "TU_CHOI_NHAN".equals(normReason)
            || "KHACH_TU_CHOI".equals(normReason)
            || isWarehouseOn3pl;
    String targetStatus = shouldReturn ? "TRA_HANG" : "DANG_GIAO_HANG";
    String labelKey = "KHACH_TU_CHOI".equals(normReason) ? "TU_CHOI_NHAN" : normReason;
    String reasonLabel = com.yofaso.shop.common.VietnameseLabels.label(labelKey);
    String fullNote = (note != null && !note.isBlank()) ? note.trim() : reasonLabel;
    if (fullNote.length() > 255) fullNote = fullNote.substring(0, 255);
    db.exec(
        "UPDATE DonHang SET TrangThaiDonHang=?, SoLanGiao=SoLanGiao+?, GhiChuDonHang=? WHERE MaDonHang=?",
        targetStatus,
        shouldReturn ? 0 : 1,
        fullNote,
        id);
    if (shouldReturn && o.get("MaNguoiDung") != null) {
      refundRedeemedPoints(
          Db.text(o, "MaNguoiDung"),
          id,
          "Hoàn điểm đổi do giao hàng không thành công đơn #" + id);
    }
    db.audit(actor, "ORDER_DELIVERY_FAILED", id);
    if (o.get("MaNguoiDung") != null) {
      notice(Db.text(o, "MaNguoiDung"), id, "Đơn giao chưa thành công: " + fullNote);
    }
    if (shouldReturn) {
      notifyRole(
          "ROLE_STAFF_WAREHOUSE",
          "Kiện hàng hoàn #" + id + " chờ tiếp nhận",
          (isCarrierReturn ? "Đối tác vận chuyển" : "Shipper")
              + " chuyển hoàn đơn #" + id + " (" + fullNote + "). Vui lòng kiểm định khi nhận kiện tại kho.",
          "DON_HANG",
          "/warehouse/fulfillment?tab=handover");
      notifyRole(
          "ROLE_SHOP_ADMIN",
          "Đơn #" + id + " chuyển trạng thái trả hàng",
          "Đơn #" + id + " chuyển hoàn về kho (" + fullNote + ").",
          "DON_HANG",
          "/admin/dashboard?tab=operations&order=" + id);
    }
    return detail(id);
  }

  /** Hoàn tất giao hàng kèm khóa ảnh POD R2 private và ghi nhận COD_VIETQR_KHI_NHAN trực tiếp vào DonHang.PhuongThucThanhToan. */
  @Transactional
  public Map<String, Object> deliverOrder(
      String id, String actor, String podKey, String collectedMethod, String transferRef) {
    transition(id, actor, "deliver", null);
    if (podKey != null && !podKey.isBlank()) {
      db.exec("UPDATE DonHang SET AnhBangChungGiaoHang=? WHERE MaDonHang=?", podKey, id);
    }
    if (collectedMethod != null
        && Set.of("VIETQR", "VIETQR_SHOP", "VIETQR_SHOP_TAI_CUA")
            .contains(collectedMethod.trim().toUpperCase(Locale.ROOT))) {
      String cleanRef = transferRef == null ? "" : transferRef.trim();
      db.exec(
          "UPDATE DonHang SET PhuongThucThanhToan='COD_VIETQR_KHI_NHAN',"
              + " MaGiaoDichNgoai=COALESCE(MaGiaoDichNgoai, ?) WHERE MaDonHang=?",
          cleanRef.isBlank() ? null : cleanRef,
          id);
    }
    return detail(id);
  }

  /** Đóng gói/giao hàng do từng endpoint staff kiểm tra quyền và assigned shipper. */
  @Transactional
  public Map<String, Object> transition(String id, String actor, String action, String shipper) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    String state = Db.text(o, "TrangThaiDonHang");
    switch (action) {
      case "pack" -> {
        requireReadyPayment(o);
        Problem.require(
            state.equals("CHO_XAC_NHAN"),
            409,
            "ORDER_STATE_INVALID",
            "Đơn chưa ở trạng thái chờ xác nhận.");
        db.exec("UPDATE DonHang SET TrangThaiDonHang='DANG_DONG_GOI' WHERE MaDonHang=?", id);
      }
      case "assign", "pickup" -> {
        requireReadyPayment(o);
        Problem.require(
            state.equals("DANG_DONG_GOI") && o.get("MaNguoiGiaoHang") == null && o.get("MaDonViVanChuyen") == null,
            409, "ORDER_STATE_INVALID", "Kiện hàng chưa sẵn sàng bàn giao.");
        Problem.require(
            db.count(
                    "SELECT COUNT(*) FROM NguoiDung n JOIN NguoiDung_VaiTro r ON"
                        + " r.MaNguoiDung=n.MaNguoiDung JOIN VaiTro v ON v.MaVaiTro=r.MaVaiTro WHERE n.MaNguoiDung=? AND"
                        + " v.TenVaiTro='ROLE_STAFF_SHIPPER' AND n.TrangThaiHoatDong='HOAT_DONG'",
                    shipper)
                > 0,
            422,
            "SHIPPER_INVALID",
            "Nhân viên không có quyền giao hàng.");
        db.exec(
            "UPDATE DonHang SET"
                + " MaNguoiGiaoHang=?,TrangThaiDonHang='DANG_GIAO_HANG',SoLanGiao=SoLanGiao+1 WHERE"
                + " MaDonHang=?",
            shipper,
            id);
        for (var line : db.rows(
            "SELECT MaBienThe FROM ChiTietDonHang WHERE MaDonHang=? ORDER BY MaBienThe", id))
          stock.move(Db.text(line, "MaBienThe"), 0, "XUAT_KHO_GIAO_HANG", id, actor, "Bàn giao kiện hàng");
        if (shipper != null && !shipper.isBlank()) {
          noticeDirect(
              shipper,
              "Đơn giao mới #" + id,
              "Kho vừa bàn giao kiện hàng #" + id + " cho tuyến giao của bạn.",
              "DON_HANG",
              "/shipper/deliveries?order=" + id);
        }
      }
      case "deliver" -> {
        boolean isAdmin = db.count(
            "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=? AND v.TenVaiTro='ROLE_SHOP_ADMIN'",
            actor) > 0;
        boolean isWarehouseOn3pl =
            o.get("MaDonViVanChuyen") != null
                && db.count(
                        "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=? AND v.TenVaiTro='ROLE_STAFF_WAREHOUSE'",
                        actor)
                    > 0;
        Problem.require(
            (isAdmin || isWarehouseOn3pl || actor.equals(o.get("MaNguoiGiaoHang"))) && state.equals("DANG_GIAO_HANG"),
            409,
            "ORDER_STATE_INVALID",
            "Không phải đơn bạn đang giao.");
        db.exec(
            "UPDATE DonHang SET"
                + " TrangThaiDonHang='HOAN_TAT',TrangThaiThanhToan='DA_THANH_TOAN',ThoiGianThanhToan=COALESCE(ThoiGianThanhToan,CURRENT_TIMESTAMP)"
                + " WHERE MaDonHang=?",
            id);
        db.exec("UPDATE NguoiDung_KhuyenMai SET TrangThai='DA_DUNG' WHERE MaDonHangDaDung=?", id);
        if (o.get("MaNguoiDung") != null) {
          String owner = Db.text(o, "MaNguoiDung");
          markSuggestionsPurchased(owner, id, null);
          awardOrderLoyalty(owner, id);
        }
      }
      case "unassign" -> {
        Problem.require(
            state.equals("DANG_GIAO_HANG"),
            409,
            "ORDER_STATE_INVALID",
            "Chỉ có thể thu hồi kiện đang ở trạng thái Đang giao hàng (chưa hoàn tất hoặc chuyển hoàn).");
        String oldShipper = Db.text(o, "MaNguoiGiaoHang");
        db.exec(
            "UPDATE DonHang SET TrangThaiDonHang='DANG_DONG_GOI',MaNguoiGiaoHang=NULL,MaDonViVanChuyen=NULL,MaVanDonNgoai=NULL,SoLanGiao=GREATEST(0,SoLanGiao-1) WHERE MaDonHang=?",
            id);
        if (!oldShipper.isBlank()) {
          noticeDirect(
              oldShipper,
              "Thu hồi kiện bàn giao #" + id,
              "Kho đã thu hồi kiện hàng #" + id + " khỏi lộ trình của bạn để điều phối lại.",
              "DON_HANG",
              "/shipper/deliveries");
        }
      }
      case "failed" -> {
        boolean isAdmin = db.count(
            "SELECT COUNT(*) FROM NguoiDung_VaiTro nv JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro WHERE nv.MaNguoiDung=? AND v.TenVaiTro='ROLE_SHOP_ADMIN'",
            actor) > 0;
        Problem.require(
            (isAdmin || actor.equals(o.get("MaNguoiGiaoHang"))) && state.equals("DANG_GIAO_HANG"),
            409,
            "ORDER_STATE_INVALID",
            "Không phải đơn bạn đang giao.");
        db.exec(
            "UPDATE DonHang SET TrangThaiDonHang='DANG_DONG_GOI',MaNguoiGiaoHang=NULL WHERE"
                + " MaDonHang=?",
            id);
      }
      default -> throw new Problem(400, "ACTION_INVALID", "Thao tác đơn không hợp lệ.");
    }
    db.audit(actor, "ORDER_" + action.toUpperCase(Locale.ROOT), id);
    if (o.get("MaNguoiDung") != null) {
      String msg = switch (action) {
        case "pack" -> "Đơn hàng #" + id + " đã được xác nhận và đang được kho đóng gói.";
        case "assign", "pickup" -> "Đơn hàng #" + id + " đã bàn giao cho shipper và đang trên đường giao đến bạn.";
        case "deliver" -> "Đơn hàng #" + id + " đã giao thành công. Điểm tích lũy đã được cộng vào tài khoản của bạn!";
        case "unassign" -> "Đơn hàng #" + id + " đang được kho điều phối lại nhân viên giao hàng.";
        case "failed" -> "Đơn hàng #" + id + " tạm hoàn về kho chờ điều phối giao lại.";
        default -> "Đơn hàng #" + id + " đã cập nhật trạng thái.";
      };
      notice(Db.text(o, "MaNguoiDung"), id, msg);
    }
    return detail(id);
  }

  /** Bàn giao kiện hàng đã đóng gói cho Đối tác vận chuyển 3PL / Đội xe gom hàng (không tạo user tài xế ngoài). */
  @Transactional
  public Map<String, Object> assignCarrier(
      String id, String actor, String carrierId, String externalTrackingCode) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    requireReadyPayment(o);
    Problem.require(
        "DANG_DONG_GOI".equals(Db.text(o, "TrangThaiDonHang"))
            && o.get("MaNguoiGiaoHang") == null
            && o.get("MaDonViVanChuyen") == null,
        409,
        "ORDER_STATE_INVALID",
        "Kiện hàng chưa ở trạng thái sẵn sàng bàn giao đối tác vận chuyển.");
    var carrier =
        db.one(
            "SELECT MaDonViVanChuyen, TenDonVi, SoDienThoaiLienHe, MauUrlTraCuu, DangHoatDong FROM DonViVanChuyen WHERE MaDonViVanChuyen=?",
            carrierId);
    Problem.require(
        ((Number) carrier.getOrDefault("DangHoatDong", 0)).intValue() == 1,
        422,
        "CARRIER_INACTIVE",
        "Đơn vị vận chuyển này đang ngừng hợp tác.");
    String cleanCode = externalTrackingCode == null ? "" : externalTrackingCode.trim();
    db.exec(
        "UPDATE DonHang SET MaNguoiGiaoHang=NULL, MaDonViVanChuyen=?, MaVanDonNgoai=?,"
            + " TrangThaiDonHang='DANG_GIAO_HANG', SoLanGiao=SoLanGiao+1 WHERE MaDonHang=?",
        carrierId,
        cleanCode.isBlank() ? null : cleanCode,
        id);
    for (var line :
        db.rows("SELECT MaBienThe FROM ChiTietDonHang WHERE MaDonHang=? ORDER BY MaBienThe", id)) {
      stock.move(
          Db.text(line, "MaBienThe"),
          0,
          "XUAT_KHO_GIAO_HANG",
          id,
          actor,
          "Bàn giao đối tác " + Db.text(carrier, "TenDonVi") + (cleanCode.isBlank() ? "" : " (" + cleanCode + ")"));
    }
    db.audit(actor, "ORDER_ASSIGN_CARRIER", id);
    if (o.get("MaNguoiDung") != null) {
      String userId = Db.text(o, "MaNguoiDung");
      String carrierName = Db.text(carrier, "TenDonVi");
      String msg =
          "Đơn hàng #" + id + " đã bàn giao cho đơn vị vận chuyển " + carrierName
              + (cleanCode.isBlank() ? "." : " (Mã vận đơn: " + cleanCode + ").");
      notice(userId, id, msg);
      if (mailSender != null && mailSender.isConfigured() && !cleanCode.isBlank()) {
        try {
          var emailRows = db.rows("SELECT Email FROM NguoiDung WHERE MaNguoiDung=? LIMIT 1", userId);
          String recipientEmail = emailRows.isEmpty() ? "" : Db.text(emailRows.getFirst(), "Email");
          if (!recipientEmail.isBlank()) {
            String tpl = Db.text(carrier, "MauUrlTraCuu");
            String trackingUrl = tpl.isBlank() ? null : tpl.replace("{code}", cleanCode);
            String carrierPhone = Db.text(carrier, "SoDienThoaiLienHe");
            String recipientName = Db.text(o, "TenNguoiNhan");
            Runnable sendEmail = () -> mailSender.sendShippingTracking(
                recipientEmail, id, recipientName, carrierName, cleanCode, trackingUrl, carrierPhone);
            if (TransactionSynchronizationManager.isSynchronizationActive()) {
              TransactionSynchronizationManager.registerSynchronization(
                  new TransactionSynchronization() {
                    @Override
                    public void afterCommit() {
                      sendEmail.run();
                    }
                  });
            } else {
              sendEmail.run();
            }
          }
        } catch (Exception ignored) {
          // Best-effort email; không ảnh hưởng giao dịch xuất kho.
        }
      }
    }
    return detail(id);
  }

  /** Chủ shop mở lại đơn bấm nhầm Hoàn tất về Đang giao hàng (kiểm tra nguyên tử MaQuyetToan IS NULL trên hàng khóa FOR UPDATE). */
  @Transactional
  public Map<String, Object> reopenDeliveredOrder(String id, String adminActor, String reason) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    Problem.require("ONLINE_APP".equals(o.get("KenhBanHang")) && "HOAN_TAT".equals(o.get("TrangThaiDonHang")),
        409, "ORDER_STATE_INVALID", "Chỉ có thể mở lại đơn Online đang ở trạng thái Hoàn tất.");
    long reviews = db.count(
        "SELECT COUNT(*) FROM DanhGiaSanPham dg JOIN ChiTietDonHang c ON c.MaChiTietDonHang=dg.MaChiTietDonHang WHERE c.MaDonHang=?",
        id);
    Problem.require(reviews == 0, 409, "ORDER_HAS_REVIEWS", "Khách hàng đã đánh giá đơn này, không thể mở lại.");
    Problem.require(
        o.get("MaQuyetToan") == null,
        409,
        "ORDER_ALREADY_SETTLED",
        "Đơn đã nằm trong phiếu quyết toán COD, không thể mở lại.");
    String pm = Db.text(o, "PhuongThucThanhToan");
    boolean isDoorQr = "COD_VIETQR_KHI_NHAN".equals(pm);
    boolean isCod = "COD_TIEN_MAT_KHI_NHAN".equals(pm) || isDoorQr;
    String cleanReason = (reason == null || reason.isBlank()) ? "Mở lại do báo nhầm hoàn tất" : reason.trim();
    db.exec(
        "UPDATE DonHang SET TrangThaiDonHang='DANG_GIAO_HANG', "
            + "PhuongThucThanhToan=CASE WHEN ? THEN 'COD_TIEN_MAT_KHI_NHAN' ELSE PhuongThucThanhToan END, "
            + "TrangThaiThanhToan=CASE WHEN ? THEN 'CHUA_THANH_TOAN' ELSE TrangThaiThanhToan END, "
            + "ThoiGianThanhToan=CASE WHEN ? THEN NULL ELSE ThoiGianThanhToan END, "
            + "AnhBangChungGiaoHang=NULL, GhiChuDonHang=? WHERE MaDonHang=?",
        isDoorQr, isCod, isCod, cleanReason.length() > 255 ? cleanReason.substring(0, 255) : cleanReason, id);
    // Giữ nguyên NguoiDung_KhuyenMai.TrangThai='DA_DUNG' vì đơn vẫn đang ở trạng thái hoạt động (DANG_GIAO_HANG).
    if (o.get("MaNguoiDung") != null) {
      // Mở lại về Đang giao hàng: CHỈ thu hồi điểm đã cộng (CONG_MUA_HANG), KHÔNG hoàn điểm đã đổi giảm giá!
      reverseOrderLoyalty(Db.text(o, "MaNguoiDung"), id);
      notice(Db.text(o, "MaNguoiDung"), id, "Đơn hàng #" + id + " đã được cập nhật lại trạng thái đang giao hàng (" + cleanReason + ").");
    }
    String shipperId = Db.text(o, "MaNguoiGiaoHang");
    if (!shipperId.isBlank()) {
      noticeDirect(shipperId, "Đã mở lại đơn #" + id,
          "Chủ shop đã mở lại đơn #" + id + " về trạng thái Đang giao hàng. Vui lòng cập nhật lại đúng thực tế.",
          "DON_HANG", "/shipper/deliveries?order=" + id);
    }
    db.audit(adminActor, "ORDER_REOPEN_DELIVERY", id);
    return detail(id);
  }

  /** Chủ shop xác nhận đã hoàn tiền cho đơn đã hủy hoặc trả hàng (chuyển TrangThaiThanhToan sang DA_HOAN_TIEN). */
  @Transactional
  public Map<String, Object> markRefunded(String id, String adminActor, String refundRef, String note) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    Problem.require(Set.of("DA_HUY", "TRA_HANG").contains(Db.text(o, "TrangThaiDonHang")),
        409, "ORDER_STATE_INVALID", "Chỉ hoàn tiền cho đơn Đã hủy hoặc Trả hàng.");
    Problem.require("DA_THANH_TOAN".equals(o.get("TrangThaiThanhToan")),
        409, "PAYMENT_STATE_INVALID", "Đơn hàng chưa thanh toán hoặc đã được hoàn tiền trước đó.");
    String cleanRef = refundRef == null ? "" : refundRef.trim();
    String noteSuffix = "Hoàn tiền" + (cleanRef.isBlank() ? "" : " GD: " + cleanRef)
        + (note == null || note.isBlank() ? "" : " (" + note.trim() + ")");
    String prevNote = Db.text(o, "GhiChuDonHang");
    String combined = prevNote.isBlank() ? noteSuffix : (prevNote + " | " + noteSuffix);
    if (combined.length() > 255) combined = combined.substring(0, 255);
    db.exec("UPDATE DonHang SET TrangThaiThanhToan='DA_HOAN_TIEN', GhiChuDonHang=? WHERE MaDonHang=?", combined, id);
    db.audit(adminActor, "ORDER_REFUNDED", id);
    if (o.get("MaNguoiDung") != null) {
      notice(Db.text(o, "MaNguoiDung"), id,
          "Cửa hàng đã hoàn tiền thành công cho đơn hàng #" + id + (cleanRef.isBlank() ? "." : " (Mã GD: " + cleanRef + ")."));
    }
    return detail(id);
  }

  private void requireReadyPayment(Map<String, Object> order) {
    Problem.require("ONLINE_APP".equals(order.get("KenhBanHang"))
        && (!"VIETQR_CHUYEN_KHOAN_ONLINE".equals(order.get("PhuongThucThanhToan"))
            || "DA_THANH_TOAN".equals(order.get("TrangThaiThanhToan"))),
        409, "ORDER_NOT_READY", "Đơn online chưa đủ điều kiện xử lý kho.");
  }

  /** Quy đổi 1 điểm tích lũy cho mỗi 10.000đ tiền hàng thực trả (không tính phí ship). */
  public static int loyaltyPointsForAmount(BigDecimal netPaid) {
    if (netPaid == null || netPaid.compareTo(BigDecimal.valueOf(10_000)) < 0) return 0;
    return netPaid.divideToIntegralValue(BigDecimal.valueOf(10_000)).intValue();
  }

  /** Số điểm tối đa hợp lệ để đổi giảm giá: bội số 10 điểm = 1.000đ, trần 500 điểm = 50.000đ, không vượt tiền hàng sau voucher. */
  public static int maxRedeemablePoints(int availablePoints, BigDecimal goodsAfterVoucher) {
    if (availablePoints < LOYALTY_POINT_STEP
        || goodsAfterVoucher == null
        || goodsAfterVoucher.compareTo(BigDecimal.valueOf((long) LOYALTY_POINT_STEP * LOYALTY_VND_PER_POINT)) < 0) {
      return 0;
    }
    int maxByGoods = goodsAfterVoucher.divideToIntegralValue(BigDecimal.valueOf(LOYALTY_VND_PER_POINT)).intValue();
    int cap = Math.min(Math.min(availablePoints, LOYALTY_MAX_REDEEM_POINTS), maxByGoods);
    return (cap / LOYALTY_POINT_STEP) * LOYALTY_POINT_STEP;
  }

  /** Chuẩn hóa số điểm áp dụng (strict=true chặn sai bội số 10 hoặc vượt số dư khi tạo đơn; strict=false làm tròn xuống khi báo giá). */
  public static int resolveRedeemedPoints(
      int availablePoints,
      BigDecimal goodsAfterVoucher,
      Integer requestedPoints,
      boolean useLoyaltyPoints,
      boolean strict) {
    int maxPts = maxRedeemablePoints(availablePoints, goodsAfterVoucher);
    if (requestedPoints != null) {
      int req = requestedPoints;
      if (req <= 0) return 0;
      if (strict) {
        Problem.require(
            req % LOYALTY_POINT_STEP == 0,
            422,
            "LOYALTY_POINTS_STEP_INVALID",
            "Điểm thưởng đổi giảm giá phải là bội số của 10 điểm (10 điểm = 1.000đ).");
        Problem.require(
            req <= LOYALTY_MAX_REDEEM_POINTS,
            422,
            "LOYALTY_POINTS_EXCEED_LIMIT",
            "Mỗi đơn hàng chỉ được đổi tối đa 500 điểm (50.000đ).");
        Problem.require(
            req <= availablePoints,
            409,
            "LOYALTY_POINTS_INSUFFICIENT",
            "Số dư điểm tích lũy hiện tại (" + availablePoints + " điểm) không đủ để đổi " + req + " điểm.");
        Problem.require(
            req <= maxPts,
            422,
            "LOYALTY_POINTS_EXCEED_ORDER",
            "Số điểm đổi vượt quá giá trị hàng hóa còn lại của đơn hàng (tối đa " + maxPts + " điểm).");
        return req;
      }
      int clamped = Math.min(req, maxPts);
      return (clamped / LOYALTY_POINT_STEP) * LOYALTY_POINT_STEP;
    }
    return useLoyaltyPoints ? maxPts : 0;
  }

  /** Tính tổng điểm xét hạng trọn đời từ toàn bộ đơn HOAN_TAT (tách khỏi số dư ví tiêu điểm để không kẹt hạng). */
  public static int computeTierPoints(Db db, String userId, int fallbackWalletPoints) {
    if (userId == null || userId.isBlank()) return Math.max(0, fallbackWalletPoints);
    var rows =
        db.rows(
            "SELECT COALESCE(SUM(FLOOR(GREATEST(0, COALESCE(ci.subtotal, 0) - d.TienGiamGia) / 10000)), 0) AS pts"
                + " FROM DonHang d"
                + " LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal"
                + "   FROM ChiTietDonHang GROUP BY MaDonHang) ci ON ci.MaDonHang=d.MaDonHang"
                + " WHERE d.MaNguoiDung=? AND d.TrangThaiDonHang='HOAN_TAT'",
            userId);
    int orderPts =
        rows.isEmpty() || rows.getFirst().get("pts") == null
            ? 0
            : ((Number) rows.getFirst().get("pts")).intValue();
    return Math.max(orderPts, Math.max(0, fallbackWalletPoints));
  }

  /** Xét nâng hạng theo thang Đồng (<100), Bạc (100..299), Vàng (300..499), Kim cương (>=500); giữ nguyên nếu đang có hạng đặc cách cao hơn. */
  public static String tierForPoints(int points, String currentTier) {
    String earnedTier =
        points >= 500 ? "KIM_CUONG" : points >= 300 ? "VANG" : points >= 100 ? "BAC" : "DONG";
    return tierRank(currentTier) > tierRank(earnedTier) ? currentTier.trim().toUpperCase(Locale.ROOT) : earnedTier;
  }

  /** Chọn hạng cao hơn giữa hai hạng khi hợp nhất hồ sơ vãng lai vào tài khoản OAuth. */
  public static String higherTier(String a, String b) {
    return tierRank(a) >= tierRank(b)
        ? (a == null || a.isBlank() ? "DONG" : a.trim().toUpperCase(Locale.ROOT))
        : (b == null || b.isBlank() ? "DONG" : b.trim().toUpperCase(Locale.ROOT));
  }

  private static int tierRank(String tier) {
    if (tier == null) return 0;
    return switch (tier.trim().toUpperCase(Locale.ROOT)) {
      case "KIM_CUONG" -> 3;
      case "VANG" -> 2;
      case "BAC" -> 1;
      default -> 0;
    };
  }

  private int earnedPointsOfOrder(String orderId) {
    var row =
        db.one(
            "SELECT GREATEST(0, COALESCE((SELECT SUM(c.SoLuong * c.DonGiaLucDatHang) FROM"
                + " ChiTietDonHang c WHERE c.MaDonHang=d.MaDonHang), 0) - d.TienGiamGia) AS netPaid"
                + " FROM DonHang d WHERE d.MaDonHang=?",
            orderId);
    return loyaltyPointsForAmount(Db.money(row, "netPaid"));
  }

  private void recordLoyaltyLedger(
      String userId, String orderId, String type, int delta, int balanceAfter, String note) {
    String safeNote = note != null && note.length() > 255 ? note.substring(0, 255) : note;
    db.exec(
        "INSERT INTO LichSuDiemThuong(MaGiaoDichDiem,MaNguoiDung,MaDonHang,LoaiGiaoDich,SoDiemThayDoi,SoDuSau,GhiChu)"
            + " VALUES(?,?,?,?,?,?,?)",
        db.nextId("GD"),
        userId,
        orderId,
        type,
        delta,
        Math.max(0, balanceAfter),
        safeNote);
  }

  /** Số điểm đã đổi cho đơn hàng nhưng chưa được hoàn lại (tính cân đối từ sổ cái LichSuDiemThuong -> idempotent). */
  private int unrefundedRedeemedPoints(String orderId) {
    var rows =
        db.rows(
            "SELECT COALESCE(SUM(SoDiemThayDoi), 0) AS net FROM LichSuDiemThuong"
                + " WHERE MaDonHang=? AND LoaiGiaoDich IN ('DOI_GIAM_GIA','HOAN_DOI_DIEM')",
            orderId);
    int net = rows.isEmpty() || rows.getFirst().get("net") == null
        ? 0
        : ((Number) rows.getFirst().get("net")).intValue();
    return Math.max(0, -net);
  }

  /** Số điểm đã cộng cho đơn hàng nhưng chưa bị thu hồi (kiểm tra giao dịch gần nhất giữa CONG_MUA_HANG & THU_HOI_CONG_DIEM). */
  private int unreversedEarnedPoints(String orderId) {
    var rows =
        db.rows(
            "SELECT LoaiGiaoDich, SoDiemThayDoi FROM LichSuDiemThuong"
                + " WHERE MaDonHang=? AND LoaiGiaoDich IN ('CONG_MUA_HANG','THU_HOI_CONG_DIEM')"
                + " ORDER BY NgayTao DESC, MaGiaoDichDiem DESC LIMIT 1",
            orderId);
    if (rows.isEmpty()) {
      return earnedPointsOfOrder(orderId);
    }
    var latest = rows.getFirst();
    if ("CONG_MUA_HANG".equals(Db.text(latest, "LoaiGiaoDich"))) {
      return Math.max(0, ((Number) latest.getOrDefault("SoDiemThayDoi", 0)).intValue());
    }
    return 0;
  }

  private void awardOrderLoyalty(String userId, String orderId) {
    if (userId == null || userId.isBlank()) return;
    // Chống cộng trùng nếu giao dịch gần nhất của đơn đã là CONG_MUA_HANG
    var existingAward =
        db.rows(
            "SELECT LoaiGiaoDich FROM LichSuDiemThuong"
                + " WHERE MaDonHang=? AND LoaiGiaoDich IN ('CONG_MUA_HANG','THU_HOI_CONG_DIEM')"
                + " ORDER BY NgayTao DESC, MaGiaoDichDiem DESC LIMIT 1",
            orderId);
    if (!existingAward.isEmpty() && "CONG_MUA_HANG".equals(Db.text(existingAward.getFirst(), "LoaiGiaoDich"))) {
      return;
    }
    int earned = earnedPointsOfOrder(orderId);
    var user =
        db.one(
            "SELECT DiemTichLuy, HangThanhVien FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE",
            userId);
    int currentPoints = ((Number) user.getOrDefault("DiemTichLuy", 0)).intValue();
    int nextPoints = Math.max(0, currentPoints + earned);
    int tierPts = computeTierPoints(db, userId, nextPoints);
    String currentTier = Db.text(user, "HangThanhVien");
    String nextTier = tierForPoints(tierPts, currentTier);
    if (nextPoints != currentPoints || !nextTier.equals(currentTier)) {
      db.exec(
          "UPDATE NguoiDung SET DiemTichLuy=?, HangThanhVien=? WHERE MaNguoiDung=?",
          nextPoints,
          nextTier,
          userId);
    }
    if (earned > 0) {
      recordLoyaltyLedger(
          userId,
          orderId,
          "CONG_MUA_HANG",
          earned,
          nextPoints,
          "Tích +" + earned + " điểm khi hoàn tất đơn #" + orderId);
    }
  }

  /** Hoàn lại điểm đã đổi cho đơn bị hủy / hết hạn VietQR / giao thất bại chuyển hoàn (idempotent 100%). */
  private void refundRedeemedPoints(String userId, String orderId, String note) {
    if (userId == null || userId.isBlank()) return;
    int refund = unrefundedRedeemedPoints(orderId);
    if (refund <= 0) return;
    var user =
        db.one(
            "SELECT DiemTichLuy FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE",
            userId);
    int currentPoints = ((Number) user.getOrDefault("DiemTichLuy", 0)).intValue();
    int nextPoints = currentPoints + refund;
    db.exec("UPDATE NguoiDung SET DiemTichLuy=? WHERE MaNguoiDung=?", nextPoints, userId);
    recordLoyaltyLedger(userId, orderId, "HOAN_DOI_DIEM", refund, nextPoints, note);
  }

  /** Thu hồi CHỈ phần điểm đã cộng (dùng khi Admin mở lại đơn giao nhầm — KHÔNG hoàn điểm đã đổi). */
  private void reverseOrderLoyalty(String userId, String orderId) {
    if (userId == null || userId.isBlank()) return;
    int toRevoke = unreversedEarnedPoints(orderId);
    if (toRevoke <= 0) return;
    var user =
        db.one(
            "SELECT DiemTichLuy FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE",
            userId);
    int currentPoints = ((Number) user.getOrDefault("DiemTichLuy", 0)).intValue();
    int actualRevoked = Math.min(currentPoints, toRevoke);
    int nextPoints = currentPoints - actualRevoked;
    if (nextPoints != currentPoints) {
      db.exec("UPDATE NguoiDung SET DiemTichLuy=? WHERE MaNguoiDung=?", nextPoints, userId);
    }
    int shortfall = toRevoke - actualRevoked;
    recordLoyaltyLedger(
        userId,
        orderId,
        "THU_HOI_CONG_DIEM",
        -actualRevoked,
        nextPoints,
        shortfall > 0
            ? "Thu hồi " + actualRevoked + "/" + toRevoke + " điểm do mở lại đơn #" + orderId + " (thiếu " + shortfall + " điểm đã tiêu)"
            : "Thu hồi -" + actualRevoked + " điểm do mở lại đơn #" + orderId);
  }

  /** Trả hàng từ HOAN_TAT: trong 1 khóa FOR UPDATE duy nhất, hoàn điểm đã đổi + thu hồi điểm đã cộng, trả về pointShortfall nếu có. */
  private int settleCompletedOrderReturnLoyalty(String userId, String orderId) {
    if (userId == null || userId.isBlank()) return 0;
    int refundPts = unrefundedRedeemedPoints(orderId);
    int revokePts = unreversedEarnedPoints(orderId);
    if (refundPts <= 0 && revokePts <= 0) return 0;
    var user =
        db.one(
            "SELECT DiemTichLuy FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE",
            userId);
    int bal = ((Number) user.getOrDefault("DiemTichLuy", 0)).intValue();
    if (refundPts > 0) {
      bal += refundPts;
      recordLoyaltyLedger(
          userId,
          orderId,
          "HOAN_DOI_DIEM",
          refundPts,
          bal,
          "Hoàn +" + refundPts + " điểm đã đổi do trả hàng đơn #" + orderId);
    }
    int shortfall = 0;
    if (revokePts > 0) {
      int actualRevoked = Math.min(bal, revokePts);
      shortfall = revokePts - actualRevoked;
      bal -= actualRevoked;
      recordLoyaltyLedger(
          userId,
          orderId,
          "THU_HOI_CONG_DIEM",
          -actualRevoked,
          bal,
          shortfall > 0
              ? "Thu hồi " + actualRevoked + "/" + revokePts + " điểm do trả hàng đơn #" + orderId + " (thiếu " + shortfall + " điểm đã tiêu)"
              : "Thu hồi -" + actualRevoked + " điểm do trả hàng đơn #" + orderId);
    }
    db.exec("UPDATE NguoiDung SET DiemTichLuy=? WHERE MaNguoiDung=?", bal, userId);
    return shortfall;
  }

  @Transactional
  public void expirePayment(String id) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    if (o.get("MaDonHang") != null
        && db.count("SELECT COUNT(*) FROM DonHang WHERE MaDonHang=? AND " + EXPIRED_PAYMENT, id) == 1)
      cancel(id, null, false, false);
  }

  static final String EXPIRED_PAYMENT =
      "KenhBanHang='ONLINE_APP' AND PhuongThucThanhToan='VIETQR_CHUYEN_KHOAN_ONLINE'"
          + " AND TrangThaiDonHang='CHO_XAC_NHAN' AND TrangThaiThanhToan='CHUA_THANH_TOAN'"
          + " AND NgayTao <= CURRENT_TIMESTAMP - INTERVAL 15 MINUTE";

  /** Chủ shop xác nhận sau khi đối soát giao dịch thực nhận. */
  @Transactional
  public Map<String, Object> markPaidOnline(String id, String transactionRef) {
    var o = db.one("SELECT * FROM DonHang WHERE MaDonHang=? FOR UPDATE", id);
    Problem.require(
        "VIETQR_CHUYEN_KHOAN_ONLINE".equals(o.get("PhuongThucThanhToan")),
        400,
        "PAYMENT_METHOD_INVALID",
        "Đơn hàng này không dùng phương thức VietQR.");
    Problem.require("CHO_XAC_NHAN".equals(o.get("TrangThaiDonHang"))
        && db.count("SELECT COUNT(*) FROM DonHang WHERE MaDonHang=?"
            + " AND NgayTao > CURRENT_TIMESTAMP - INTERVAL 15 MINUTE", id) == 1,
        409, "PAYMENT_EXPIRED", "Đơn đã hết hạn hoặc đã đóng. Hãy đối soát khoản tiền đến muộn.");
    Problem.require(db.count("SELECT COUNT(*) FROM DonHang WHERE MaGiaoDichNgoai=?", transactionRef) == 0,
        409, "PAYMENT_REFERENCE_USED", "Mã giao dịch này đã được sử dụng.");
    Problem.require(
        "CHUA_THANH_TOAN".equals(o.get("TrangThaiThanhToan")),
        409,
        "ALREADY_PAID",
        "Đơn hàng đã được ghi nhận thanh toán trước đó.");
    db.exec(
        "UPDATE DonHang SET TrangThaiThanhToan='DA_THANH_TOAN', ThoiGianThanhToan=CURRENT_TIMESTAMP,"
            + " MaGiaoDichNgoai=? WHERE MaDonHang=?",
        transactionRef,
        id);
    db.audit("SYSTEM", "ORDER_PAID_VIETQR", id);
    if (o.get("MaNguoiDung") != null) {
      notice(Db.text(o, "MaNguoiDung"), id, "Đã ghi nhận thanh toán VietQR thành công.");
    }
    return detail(id);
  }

  /** Thông báo gọn, không nhét địa chỉ/số điện thoại vào log. */
  private void notice(String user, String id, String message) {
    noticeDirect(user, "Cập nhật đơn hàng #" + id, message, "DON_HANG", "/orders/" + id);
  }

  private void noticeDirect(String userId, String title, String content, String type, String link) {
    if (notifications != null) {
      notifications.notifyUser(userId, title, content, type, link);
      return;
    }
    try {
      db.exec(
          "INSERT INTO ThongBao(MaThongBao,MaNguoiDung,TieuDe,NoiDung,LoaiThongBao,LienKetDieuHuong)"
              + " VALUES(?,?,?,?,?,?)",
          Db.id("TB"),
          userId,
          title,
          content,
          type,
          link);
    } catch (Exception ignored) {}
  }

  private void notifyRole(String roleName, String title, String content, String type, String link) {
    if (notifications != null) {
      notifications.notifyRole(roleName, title, content, type, link);
      return;
    }
    try {
      var users =
          db.rows(
              "SELECT DISTINCT u.MaNguoiDung AS id FROM NguoiDung u"
                  + " JOIN NguoiDung_VaiTro nv ON nv.MaNguoiDung=u.MaNguoiDung"
                  + " JOIN VaiTro v ON v.MaVaiTro=nv.MaVaiTro"
                  + " WHERE v.TenVaiTro=? AND u.TrangThaiHoatDong='HOAT_DONG'",
              roleName);
      for (var u : users) {
        noticeDirect(Db.text(u, "id"), title, content, type, link);
      }
    } catch (Exception ignored) {}
  }
}
