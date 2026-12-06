package com.yofaso.shop.catalog;

import com.yofaso.shop.ai.MediaService;
import com.yofaso.shop.common.*;
import com.yofaso.shop.order.InventoryService;
import java.math.BigDecimal;
import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Catalog theo ERD: sản phẩm chung, SKU riêng size/màu và ảnh gắn đúng SKU. */
@Service
public class CatalogService {
  public static final String PRODUCT =
      "SELECT MaSanPham AS productId,MaDanhMuc AS categoryId,TenSanPham AS name,MoTaChiTiet AS"
          + " description,ChatLieu AS material,KieuDang AS fit,LoaiCapQuan AS"
          + " waist,ChieuDaiTrangPhuc AS length,LoaiHoaTiet AS pattern,PhanLoaiVTON AS"
          + " vtonCategory,TieuLoaiTrangPhuc AS subtype,TrangThaiSanPham AS status FROM SanPham";
  public static final String VARIANT =
      "SELECT MaBienThe AS variantId,MaSanPham AS productId,MaQuanLyHangHoa AS sku,KichCo AS"
          + " size,TenMau AS colorName,MaMauSac AS colors,GiaNiemYet AS price,GiaKhuyenMai AS"
          + " salePrice,SoLuongTonKho AS stock,ViTriGiaKe AS shelf,TrangThai AS status FROM"
          + " BienTheSanPham";
  private final Db db;
  private final InventoryService inventory;
  private final MediaService media;

  /** Nhận repository SQL, kho single pool và storage ảnh. */
  public CatalogService(Db db, InventoryService inventory, MediaService media) {
    this.db = db;
    this.inventory = inventory;
    this.media = media;
  }

  /** Danh sách công khai chỉ gồm sản phẩm đang bán, lọc SKU bằng EXISTS tránh trùng hàng. */
  public Map<String, Object> browse(
      String q,
      String category,
      String size,
      String color,
      BigDecimal min,
      BigDecimal max,
      int page,
      int limit) {
    return browse(q,category,size,color,min,max,page,limit,"","","","",false);
  }

  /** Bộ lọc dùng chung cho public/staff; SQL luôn bind giá trị, staff mới được thấy draft. */
  public Map<String,Object> browse(String q,String category,String size,String color,BigDecimal min,BigDecimal max,
      int page,int limit,String material,String fit,String pattern,String status,boolean staff) {
    return browse(q,category,size,color,min,max,page,limit,material,fit,pattern,status,staff,"","","newest");
  }

  /** Mở rộng bộ lọc hỗ trợ VTON category, giới tính (Nam/Nữ) và sắp xếp. */
  public Map<String,Object> browse(String q,String category,String size,String color,BigDecimal min,BigDecimal max,
      int page,int limit,String material,String fit,String pattern,String status,boolean staff,
      String vtonCategory,String gender,String sort) {
    int offset=Db.offset(page,limit);
    if ("all".equalsIgnoreCase(vtonCategory)) vtonCategory = "";
    if ("all".equalsIgnoreCase(gender)) gender = "";
    Problem.require(q.length()<=100 && category.length()<=20 && size.length()<=10 && color.length()<=100 && material.length()<=100
        && min.signum()>=0 && max.compareTo(min)>=0,400,"FILTER_INVALID","Bộ lọc hoặc khoảng giá không hợp lệ.");
    Problem.require(fit.isEmpty() || Set.of("OM_SAT","SUONG_VUA","RONG_OVERSIZE").contains(fit),400,"FILTER_INVALID","Kiểu dáng không hợp lệ.");
    Problem.require(pattern.isEmpty() || Set.of("VAI_TRON","HOA_TIET_NHO","HOA_TIET_LON","KE_SOC","KE_CARO","IN_HINH").contains(pattern),400,"FILTER_INVALID","Họa tiết không hợp lệ.");
    Problem.require(status.isEmpty() || Set.of("BAN_NHAP","DANG_XU_LY_AI","DANG_KINH_DOANH","TAM_NGUNG","NGUNG_KINH_DOANH").contains(status),400,"FILTER_INVALID","Trạng thái không hợp lệ.");
    Problem.require(vtonCategory == null || vtonCategory.isEmpty() || Set.of("upper_body","lower_body","dress").contains(vtonCategory),400,"FILTER_INVALID","Phân loại VTON không hợp lệ.");
    Problem.require(gender == null || gender.isEmpty() || Set.of("NAM","NU").contains(gender),400,"FILTER_INVALID","Giới tính không hợp lệ.");

    String vton = vtonCategory == null ? "" : vtonCategory;
    String gen = gender == null ? "" : gender;

    String where=" WHERE (?='' OR TenSanPham LIKE ? OR MaSanPham LIKE ? OR EXISTS(SELECT 1 FROM BienTheSanPham bq WHERE bq.MaSanPham=SanPham.MaSanPham AND bq.MaQuanLyHangHoa LIKE ?))"
      +" AND (?='' OR MaDanhMuc=? OR MaDanhMuc IN (SELECT d.MaDanhMuc FROM DanhMuc d WHERE d.MaDanhMucCha=? OR d.MaDanhMucCha IN (SELECT sub.MaDanhMuc FROM DanhMuc sub WHERE sub.MaDanhMucCha=?)))"
      +" AND (?='' OR ChatLieu=?)"
      +" AND (?='' OR KieuDang=?)"
      +" AND (?='' OR LoaiHoaTiet=?)"
      +" AND (?='' OR TrangThaiSanPham=?)"
      +" AND (?='' OR PhanLoaiVTON=?)"
      +" AND (?='' OR (?='NAM' AND MaDanhMuc IN (SELECT d1.MaDanhMuc FROM DanhMuc d1 WHERE d1.MaDanhMuc='DM000001' OR d1.MaDanhMucCha='DM000001' OR d1.MaDanhMucCha IN (SELECT s1.MaDanhMuc FROM DanhMuc s1 WHERE s1.MaDanhMucCha='DM000001')))"
      +"       OR (?='NU' AND MaDanhMuc IN (SELECT d2.MaDanhMuc FROM DanhMuc d2 WHERE d2.MaDanhMuc='DM000002' OR d2.MaDanhMucCha='DM000002' OR d2.MaDanhMucCha IN (SELECT s2.MaDanhMuc FROM DanhMuc s2 WHERE s2.MaDanhMucCha='DM000002'))))"
      +" AND (? OR EXISTS(SELECT 1 FROM BienTheSanPham b WHERE b.MaSanPham=SanPham.MaSanPham"
      + (staff ? "" : " AND b.TrangThai<>'NGUNG_BAN'")
      +" AND (?='' OR b.KichCo=?) AND (?='' OR b.TenMau LIKE ? OR b.MaMauSac=? OR FIND_IN_SET(?,b.MaMauSac)>0)"
      +" AND COALESCE(b.GiaKhuyenMai,b.GiaNiemYet)>=? AND COALESCE(b.GiaKhuyenMai,b.GiaNiemYet)<=?))";
    String visibleStatus=staff ? status : "DANG_KINH_DOANH";
    boolean noSkuFilter=staff && size.isEmpty() && color.isEmpty() && min.signum()==0 && max.compareTo(new BigDecimal("9999999999"))==0;
    Object[] args={q,"%"+q+"%","%"+q+"%","%"+q+"%",category,category,category,category,material,material,fit,fit,pattern,pattern,visibleStatus,visibleStatus,
      vton,vton,gen,gen,gen,noSkuFilter,size,size,color,"%"+color+"%",color,color,min,max};
    var all = new ArrayList<>(Arrays.asList(args));
    all.add(limit);
    all.add(offset);

    String orderBy = " ORDER BY NgayTao DESC,MaSanPham";
    if ("price_asc".equals(sort)) {
      orderBy = " ORDER BY (SELECT MIN(COALESCE(GiaKhuyenMai,GiaNiemYet)) FROM BienTheSanPham WHERE MaSanPham=SanPham.MaSanPham) ASC, MaSanPham";
    } else if ("price_desc".equals(sort)) {
      orderBy = " ORDER BY (SELECT MIN(COALESCE(GiaKhuyenMai,GiaNiemYet)) FROM BienTheSanPham WHERE MaSanPham=SanPham.MaSanPham) DESC, MaSanPham";
    } else if ("best_selling".equals(sort)) {
      orderBy = " ORDER BY (SELECT COALESCE(SUM(c.SoLuong), 0) FROM BienTheSanPham b JOIN ChiTietDonHang c ON c.MaBienThe=b.MaBienThe JOIN DonHang d ON d.MaDonHang=c.MaDonHang WHERE b.MaSanPham=SanPham.MaSanPham AND d.TrangThaiDonHang IN ('HOAN_TAT','DANG_GIAO_HANG','DANG_DONG_GOI','CHO_XAC_NHAN')) DESC, MaSanPham";
    } else if ("rating".equals(sort) || "top_rated".equals(sort)) {
      orderBy = " ORDER BY (SELECT COALESCE(AVG(SoSao), 0) FROM DanhGiaSanPham WHERE MaSanPham=SanPham.MaSanPham AND TrangThaiDuyet='DA_HIEN_THI') DESC, MaSanPham";
    }

    var items = db.rows(PRODUCT + where + orderBy + " LIMIT ? OFFSET ?", all.toArray());
    enrichCards(items, staff);
    return Map.of(
        "items", items,
        "total",
        db.count("SELECT COUNT(*) FROM SanPham" + where, args),
        "page",
        page,
        "size",
        limit);
  }

  /** Bổ sung ảnh bìa, giá niêm yết/khuyến mãi, SKU, sao đánh giá và lượt bán theo lô. */
  private void enrichCards(List<Map<String, Object>> items, boolean staff) {
    if (items.isEmpty()) return;
    Object[] ids = items.stream().map(p -> p.get("productId")).toArray();
    String marks = String.join(",", Collections.nCopies(ids.length, "?"));

    Map<String, Object> minPrices = new HashMap<>();
    Map<String, Object> maxPrices = new HashMap<>();
    Map<String, Object> origPrices = new HashMap<>();
    for (var row : db.rows("SELECT MaSanPham AS productId,MIN(COALESCE(GiaKhuyenMai,GiaNiemYet)) AS minPrice,MAX(COALESCE(GiaKhuyenMai,GiaNiemYet)) AS maxPrice,MAX(GiaNiemYet) AS originalPrice FROM BienTheSanPham WHERE MaSanPham IN (" + marks + ")" + (staff ? "" : " AND TrangThai<>'NGUNG_BAN'") + " GROUP BY MaSanPham", ids)) {
      String pid = row.get("productId").toString();
      minPrices.put(pid, row.get("minPrice"));
      maxPrices.put(pid, row.get("maxPrice"));
      origPrices.put(pid, row.get("originalPrice"));
    }

    Map<String, String> covers = new HashMap<>();
    for (var row : db.rows("SELECT MaSanPham AS productId,MaHinhAnh AS imageId FROM HinhAnhSanPham WHERE MaSanPham IN (" + marks + ") ORDER BY LaAnhDaiDien DESC,ThuTuHienThi,MaHinhAnh", ids))
      covers.putIfAbsent(row.get("productId").toString(), "/api/v1/catalog/images/" + row.get("imageId") + "/content?kind=original");

    Map<String, String> skus = new HashMap<>();
    Map<String, List<String>> allSkus = new HashMap<>();
    for (var row : db.rows("SELECT MaSanPham AS productId,MaQuanLyHangHoa AS sku FROM BienTheSanPham WHERE MaSanPham IN (" + marks + ") ORDER BY MaBienThe", ids)) {
      String pid = row.get("productId").toString();
      String skuVal = String.valueOf(row.get("sku"));
      skus.putIfAbsent(pid, skuVal);
      if (!skuVal.isBlank() && !"null".equalsIgnoreCase(skuVal)) {
        allSkus.computeIfAbsent(pid, k -> new ArrayList<>()).add(skuVal);
      }
    }

    Map<String, Object> ratings = new HashMap<>();
    Map<String, Object> reviewCounts = new HashMap<>();
    for (var row : db.rows("SELECT MaSanPham AS productId,ROUND(AVG(SoSao), 1) AS avgRating,COUNT(MaDanhGia) AS reviewCount FROM DanhGiaSanPham WHERE MaSanPham IN (" + marks + ") AND TrangThaiDuyet='DA_HIEN_THI' GROUP BY MaSanPham", ids)) {
      ratings.put(row.get("productId").toString(), row.get("avgRating"));
      reviewCounts.put(row.get("productId").toString(), row.get("reviewCount"));
    }

    Map<String, Object> soldCounts = new HashMap<>();
    for (var row : db.rows("SELECT b.MaSanPham AS productId,COALESCE(SUM(c.SoLuong), 0) AS soldCount FROM BienTheSanPham b JOIN ChiTietDonHang c ON c.MaBienThe=b.MaBienThe JOIN DonHang d ON d.MaDonHang=c.MaDonHang WHERE b.MaSanPham IN (" + marks + ") AND d.TrangThaiDonHang IN ('HOAN_TAT','DANG_GIAO_HANG','DANG_DONG_GOI','CHO_XAC_NHAN') GROUP BY b.MaSanPham", ids)) {
      soldCounts.put(row.get("productId").toString(), row.get("soldCount"));
    }

    Map<String, List<Map<String, String>>> colorSwatches = new HashMap<>();
    for (var row : db.rows("SELECT DISTINCT b.MaSanPham AS productId,b.MaMauSac AS hex,b.TenMau AS name FROM BienTheSanPham b WHERE b.MaSanPham IN (" + marks + ") AND b.MaMauSac IS NOT NULL AND b.MaMauSac<>'' ORDER BY b.MaSanPham, b.TenMau", ids)) {
      String pid = row.get("productId").toString();
      colorSwatches.computeIfAbsent(pid, k -> new ArrayList<>()).add(Map.of(
          "hex", String.valueOf(row.get("hex")),
          "name", String.valueOf(row.get("name"))
      ));
    }

    Map<String, String> catParents = new HashMap<>();
    for (var row : db.rows("SELECT MaDanhMuc AS id, MaDanhMucCha AS parentId FROM DanhMuc")) {
      catParents.put(Db.text(row, "id"), Db.text(row, "parentId"));
    }

    for (var item : items) {
      String id = item.get("productId").toString();
      item.put("gender", resolveGender(Db.text(item, "categoryId"), catParents));
      BigDecimal minP = minPrices.get(id) != null ? new BigDecimal(minPrices.get(id).toString()) : null;
      BigDecimal maxP = maxPrices.get(id) != null ? new BigDecimal(maxPrices.get(id).toString()) : minP;
      BigDecimal origP = origPrices.get(id) != null ? new BigDecimal(origPrices.get(id).toString()) : null;
      item.put("minPrice", minP);
      item.put("maxPrice", maxP);
      item.put("originalPrice", origP);
      boolean hasDiscount = origP != null && minP != null && origP.compareTo(minP) > 0;
      item.put("hasDiscount", hasDiscount);
      int discountPercent = (hasDiscount && origP != null && minP != null)
          ? (int) Math.round((1.0 - minP.doubleValue() / origP.doubleValue()) * 100)
          : 0;
      item.put("discountPercent", discountPercent);
      String cover = covers.get(id);
      item.put("coverUrl", cover);
      if (staff && cover != null)
        item.put("adminCoverUrl", cover.replace("/catalog/images/", "/admin/products/" + id + "/images/"));
      item.put("sku", skus.getOrDefault(id, id));
      item.put("skus", allSkus.getOrDefault(id, List.of()));
      Number avgR = (Number) ratings.get(id);
      item.put("avgRating", avgR != null ? avgR.doubleValue() : 0.0);
      Number rCount = (Number) reviewCounts.get(id);
      item.put("reviewCount", rCount != null ? rCount.intValue() : 0);
      Number sCount = (Number) soldCounts.get(id);
      item.put("soldCount", sCount != null ? sCount.intValue() : 0);
      item.put("colorSwatches", colorSwatches.getOrDefault(id, List.of()));
    }
  }

  private String resolveGender(String categoryId, Map<String, String> parents) {
    String cur = categoryId;
    var visited = new HashSet<String>();
    while (cur != null && !cur.isBlank() && visited.add(cur)) {
      if ("DM000001".equals(cur)) return "NAM";
      if ("DM000002".equals(cur)) return "NU";
      cur = parents.getOrDefault(cur, "");
    }
    return null;
  }

  /** Chi tiết công khai hoặc quản trị; tuyệt đối không lộ bản nháp qua public. */
  public Map<String, Object> detail(String id, boolean admin) {
    var p =
        db.one(
            PRODUCT
                + " WHERE MaSanPham=?"
                + (admin ? "" : " AND TrangThaiSanPham='DANG_KINH_DOANH'"),
            id);
    Map<String, String> catParents = new HashMap<>();
    for (var row : db.rows("SELECT MaDanhMuc AS id, MaDanhMucCha AS parentId FROM DanhMuc")) {
      catParents.put(Db.text(row, "id"), Db.text(row, "parentId"));
    }
    p.put("gender", resolveGender(Db.text(p, "categoryId"), catParents));
    var variants = db.rows(VARIANT + " WHERE MaSanPham=?" + (admin ? "" : " AND TrangThai<>'NGUNG_BAN'"), id);
    p.put("variants", variants);
    var imgs = images(id);
    if (admin) {
      var meta = db.one("SELECT BangMauTrichXuat,DuongDanMatNaVungThayDo FROM SanPham WHERE MaSanPham=?", id);
      p.put("extractedPalette", meta.get("BangMauTrichXuat"));
      String maskPath = Db.text(meta, "DuongDanMatNaVungThayDo");
      p.put("maskPath", maskPath.isEmpty() ? null : maskPath);
      p.put("maskUrl", maskPath.isEmpty() ? null : "/api/v1/admin/products/" + id + "/mask/content");
      for (var img : imgs) {
        String imgBase = "/api/v1/admin/products/" + id + "/images/" + img.get("imageId") + "/content?kind=";
        img.put("adminOriginalUrl", imgBase + "original");
        img.put("adminCutoutUrl", img.get("cutoutAssetId") == null ? null : imgBase + "cutout");
      }
    }
    p.put("images", imgs);

    var ratingRows = db.rows("SELECT ROUND(AVG(SoSao), 1) AS avgRating, COUNT(MaDanhGia) AS reviewCount FROM DanhGiaSanPham WHERE MaSanPham=? AND TrangThaiDuyet='DA_HIEN_THI'", id);
    if (!ratingRows.isEmpty() && ratingRows.getFirst().get("avgRating") != null) {
      var r = ratingRows.getFirst();
      Number avg = (Number) r.get("avgRating");
      p.put("avgRating", avg != null ? avg.doubleValue() : 0.0);
      p.put("reviewCount", r.get("reviewCount") != null ? ((Number) r.get("reviewCount")).intValue() : 0);
    } else {
      p.put("avgRating", 0.0);
      p.put("reviewCount", 0);
    }
    var soldRows = db.rows("SELECT COALESCE(SUM(c.SoLuong), 0) AS soldCount FROM BienTheSanPham b JOIN ChiTietDonHang c ON c.MaBienThe=b.MaBienThe JOIN DonHang d ON d.MaDonHang=c.MaDonHang WHERE b.MaSanPham=? AND d.TrangThaiDonHang IN ('HOAN_TAT','DANG_GIAO_HANG','DANG_DONG_GOI','CHO_XAC_NHAN')", id);
    p.put("soldCount", !soldRows.isEmpty() && soldRows.getFirst().get("soldCount") != null ? soldRows.getFirst().get("soldCount") : 0);

    BigDecimal minPrice = null;
    BigDecimal origPrice = null;
    for (var v : variants) {
      BigDecimal price = v.get("price") != null ? new BigDecimal(v.get("price").toString()) : null;
      BigDecimal salePrice = v.get("salePrice") != null ? new BigDecimal(v.get("salePrice").toString()) : null;
      BigDecimal effective = (salePrice != null && salePrice.compareTo(BigDecimal.ZERO) > 0) ? salePrice : price;
      if (effective != null && (minPrice == null || effective.compareTo(minPrice) < 0)) minPrice = effective;
      if (price != null && (origPrice == null || price.compareTo(origPrice) > 0)) origPrice = price;
    }
    p.put("minPrice", minPrice);
    p.put("originalPrice", origPrice);
    boolean hasDiscount = origPrice != null && minPrice != null && origPrice.compareTo(minPrice) > 0;
    p.put("hasDiscount", hasDiscount);
    int detailDiscountPercent = (hasDiscount && origPrice != null && minPrice != null)
        ? (int) Math.round((1.0 - minPrice.doubleValue() / origPrice.doubleValue()) * 100)
        : 0;
    p.put("discountPercent", detailDiscountPercent);

    return p;
  }

  /** Ảnh công khai không bao gồm metadata thô/path trên filesystem. */
  public List<Map<String, Object>> images(String id) {
    var rows = db.rows(
        "SELECT MaHinhAnh AS imageId,DuongDanAnhGoc AS"
            + " originalAssetId,DuongDanAnhBocNen AS cutoutAssetId,MaMauSac AS colors,LaAnhDaiDien AS cover,ThuTuHienThi AS position FROM"
            + " HinhAnhSanPham WHERE MaSanPham=? ORDER BY ThuTuHienThi,MaHinhAnh",
        id);
    for (var image : rows) {
      String base = "/api/v1/catalog/images/" + image.get("imageId") + "/content?kind=";
      image.put("originalUrl", base + "original");
      image.put("cutoutUrl", image.get("cutoutAssetId") == null ? null : base + "cutout");
      String orig = (String) image.get("originalAssetId");
      image.put("role", (orig != null && orig.contains("--ref")) ? "reference" : "garment");
    }
    return rows;
  }


  /** Tạo/sửa sản phẩm bằng các field đã kiểm tra, không mass assignment. */
  @Transactional
  public String save(String id, CatalogController.Product b, String actor) {
    db.one("SELECT MaDanhMuc FROM DanhMuc WHERE MaDanhMuc=?", b.categoryId());
    boolean create = id == null;
    if (create) id = Db.id("SP");
    else db.one("SELECT MaSanPham FROM SanPham WHERE MaSanPham=? FOR UPDATE", id);
    if (create)
      db.exec(
          "INSERT INTO SanPham(MaSanPham,MaDanhMuc,TenSanPham) VALUES(?,?,?)",
          id,
          b.categoryId(),
          b.name());
    db.exec(
        "UPDATE SanPham SET"
            + " MaDanhMuc=?,TenSanPham=?,MoTaChiTiet=?,ChatLieu=?,KieuDang=?,LoaiCapQuan=?,ChieuDaiTrangPhuc=?,LoaiHoaTiet=?,PhanLoaiVTON=?,TieuLoaiTrangPhuc=?"
            + (b.extractedPalette() != null ? ",BangMauTrichXuat=?" : "")
            + " WHERE MaSanPham=?",
        b.extractedPalette() != null
            ? new Object[] {
                b.categoryId(),
                b.name(),
                b.description(),
                b.material(),
                b.fit(),
                b.waist(),
                b.length(),
                b.pattern(),
                b.vtonCategory(),
                b.subtype(),
                b.extractedPalette(),
                id
              }
            : new Object[] {
                b.categoryId(),
                b.name(),
                b.description(),
                b.material(),
                b.fit(),
                b.waist(),
                b.length(),
                b.pattern(),
                b.vtonCategory(),
                b.subtype(),
                id
              });
    db.audit(actor, create ? "PRODUCT_CREATE" : "PRODUCT_UPDATE", id);
    return id;
  }

  /** Cập nhật nhanh phân loại VTON và tiểu loại DeepFashion2 từ AI Inspector. */
  @Transactional
  public Map<String, Object> updateVton(
      String id, String vtonCategory, String subtype, String actor) {
    db.one("SELECT MaSanPham FROM SanPham WHERE MaSanPham=? FOR UPDATE", id);
    if (subtype != null && !subtype.isBlank()) {
      db.exec(
          "UPDATE SanPham SET PhanLoaiVTON=?,TieuLoaiTrangPhuc=? WHERE MaSanPham=?",
          vtonCategory,
          subtype,
          id);
    } else {
      db.exec("UPDATE SanPham SET PhanLoaiVTON=? WHERE MaSanPham=?", vtonCategory, id);
    }
    db.audit(actor, "PRODUCT_VTON_UPDATE", id);
    return detail(id, true);
  }

  /** Đồng bộ ảnh sản phẩm theo nhóm màu, tải lên Cloudflare R2 public & private theo chuẩn thiết kế. */
  @Transactional
  public List<Map<String, Object>> saveImages(
      String productId, CatalogController.ProductImages body, String actor) {
    db.one("SELECT MaSanPham FROM SanPham WHERE MaSanPham=? FOR UPDATE", productId);
    if (body.extractedPalette() != null) {
      db.exec(
          "UPDATE SanPham SET BangMauTrichXuat=? WHERE MaSanPham=?",
          body.extractedPalette(),
          productId);
    }

    String productStorageCode = media.catalogStorageCode(productId);

    // Đồng bộ Mask nếu có maskAssetId
    if (body.maskAssetId() != null && !body.maskAssetId().isBlank()) {
      String maskAsset = body.maskAssetId();
      if (maskAsset.matches("[a-f0-9-]{32,36}")) {
        var mask = media.owned(maskAsset, actor);
        Problem.require("mask".equals(mask.get("RoleName")) && !Boolean.TRUE.equals(mask.get("Simulated")),
            422, "MASK_INVALID", "Cần mask từ kết quả AI thật.");
        String r2Mask = media.publishCatalog(productStorageCode, 1, "mask", maskAsset);
        db.exec("UPDATE SanPham SET DuongDanMatNaVungThayDo=? WHERE MaSanPham=?", r2Mask, productId);
      } else {
        var product = db.one("SELECT DuongDanMatNaVungThayDo FROM SanPham WHERE MaSanPham=?", productId);
        Problem.require(maskAsset.equals(product.get("DuongDanMatNaVungThayDo")),
            422, "MASK_INVALID", "Mask không thuộc sản phẩm.");
      }
    }

    var existingRows = db.rows(
        "SELECT MaHinhAnh,DuongDanAnhGoc,DuongDanAnhBocNen FROM HinhAnhSanPham WHERE MaSanPham=?", productId);
    Set<String> keepIds = new HashSet<>();

    int refIdx = 0;
    int garmentIdx = 0;

    for (var item : body.images()) {
      boolean isRef = "reference".equalsIgnoreCase(item.role()) || item.assetId().contains("--ref");

      if (isRef) {
        refIdx++;
      } else {
        garmentIdx++;
      }

      int filePos = isRef ? refIdx : garmentIdx;
      String finalOriginal = item.assetId();
      String finalCutout = item.cutoutAssetId();

      var existing = existingRows.stream().filter(row -> Objects.equals(row.get("MaHinhAnh"), item.imageId())).findFirst();
      Problem.require(item.imageId() == null || existing.isPresent(), 422, "IMAGE_INVALID", "Ảnh không thuộc sản phẩm.");
      Problem.require(finalOriginal.matches("[a-f0-9-]{32,36}")
              || existing.filter(row -> item.assetId().equals(row.get("DuongDanAnhGoc"))).isPresent(),
          422, "IMAGE_INVALID", "Hãy tải ảnh lên trước khi lưu.");
      Problem.require(finalCutout == null || finalCutout.matches("[a-f0-9-]{32,36}")
              || existing.filter(row -> Objects.equals(item.cutoutAssetId(), row.get("DuongDanAnhBocNen"))).isPresent(),
          422, "CUTOUT_INVALID", "Ảnh bóc nền không thuộc sản phẩm.");

      // Nếu assetId là file tạm local (UUID), tải lên Cloudflare R2
      if (finalOriginal.matches("[a-f0-9-]{32,36}")) {
        var source = media.owned(finalOriginal, actor);
        Problem.require((isRef ? "reference" : "garment").equals(source.get("RoleName")),
            422, "ASSET_ROLE_INVALID", "Ảnh không đúng loại dùng cho sản phẩm.");
        String storageCode = productStorageCode;
        if (isRef) media.publishCatalog(storageCode, filePos, "reference", finalOriginal);
        finalOriginal = media.publishCatalog(storageCode, filePos,
            isRef ? "reference_original" : "original", finalOriginal);
      }
      if (finalCutout != null && finalCutout.matches("[a-f0-9-]{32,36}")) {
        var cutout = media.owned(finalCutout, actor);
        Problem.require("cutout".equals(cutout.get("RoleName")) && !Boolean.TRUE.equals(cutout.get("Simulated")),
            422, "CUTOUT_INVALID", "Cần ảnh bóc nền từ kết quả AI thật.");
        finalCutout = media.publishCatalog(productStorageCode, filePos, "cutout", finalCutout);
      }

      String imgId = item.imageId();
      int isCover = (isRef && filePos == 1) ? 1 : (item.cover() ? 1 : 0);
      int displayOrder = item.position() > 0 ? item.position() : (isRef ? filePos : (refIdx + filePos));

      if (imgId != null && !imgId.isBlank()) {
        keepIds.add(imgId);
        db.exec(
            "UPDATE HinhAnhSanPham SET DuongDanAnhGoc=?,DuongDanAnhBocNen=?,MaMauSac=?,LaAnhDaiDien=?,ThuTuHienThi=? WHERE MaHinhAnh=? AND MaSanPham=?",
            finalOriginal,
            finalCutout,
            item.colors(),
            isCover,
            displayOrder,
            imgId,
            productId);
      } else {
        String newId = Db.id("HA");
        keepIds.add(newId);
        db.exec(
            "INSERT INTO HinhAnhSanPham(MaHinhAnh,MaSanPham,DuongDanAnhGoc,DuongDanAnhBocNen,MaMauSac,LaAnhDaiDien,ThuTuHienThi)"
                + " VALUES(?,?,?,?,?,?,?)",
            newId,
            productId,
            finalOriginal,
            finalCutout,
            item.colors(),
            isCover,
            displayOrder);
      }
    }
    for (var row : existingRows) {
      String oldId = row.get("MaHinhAnh").toString();
      if (!keepIds.contains(oldId)) {
        db.exec("DELETE FROM HinhAnhSanPham WHERE MaHinhAnh=? AND MaSanPham=?", oldId, productId);
      }
    }
    db.audit(actor, "PRODUCT_IMAGES_SYNC", productId);
    return images(productId);
  }

  /** Công bố chỉ khi có SKU, ảnh sạch đúng SKU và metadata do nhân viên duyệt. */
  @Transactional
  public Map<String, Object> publish(String id, String actor) {
    var product = db.one("SELECT TrangThaiSanPham FROM SanPham WHERE MaSanPham=? FOR UPDATE", id);
    Problem.require(!"DANG_XU_LY_AI".equals(product.get("TrangThaiSanPham")),
        409, "ANALYSIS_ACTIVE", "Chờ phân tích AI hoàn tất trước khi công bố.");
    long variants = db.count("SELECT COUNT(*) FROM BienTheSanPham WHERE MaSanPham=? AND TrangThai<>'NGUNG_BAN'", id);
    long ready =
        db.count(
            "SELECT COUNT(DISTINCT b.MaBienThe) FROM BienTheSanPham b JOIN SanPham p ON p.MaSanPham=b.MaSanPham JOIN HinhAnhSanPham h ON h.MaSanPham=b.MaSanPham AND h.MaMauSac=b.MaMauSac WHERE b.MaSanPham=? AND b.TrangThai<>'NGUNG_BAN' AND b.GiaNiemYet>0 AND h.DuongDanAnhBocNen LIKE 'catalog/products/%' AND (p.DuongDanMatNaVungThayDo LIKE 'catalog-processing/products/%' OR p.DuongDanMatNaVungThayDo LIKE 'catalog/products/%')",
            id);
    Problem.require(
        variants > 0 && ready == variants,
        409,
        "CATALOG_NOT_READY",
        "Cần ít nhất một SKU chưa ngừng bán. Mỗi SKU đó phải có giá dương, ảnh bóc nền và mask.");
    db.exec("UPDATE SanPham SET TrangThaiSanPham='DANG_KINH_DOANH' WHERE MaSanPham=?", id);
    db.audit(actor, "PRODUCT_PUBLISH", id);
    return detail(id, true);
  }

  /** SKU mới tồn ban đầu mặc định 0; nếu Admin nhập stock thì ghi nhận qua ledger kho. */
  public String variant(String product, String id, CatalogController.Variant b, String actor) {
    db.one("SELECT MaSanPham FROM SanPham WHERE MaSanPham=? FOR UPDATE", product);
    Problem.require(
        b.salePrice() == null || b.salePrice().compareTo(b.price()) <= 0,
        422,
        "PRICE_INVALID",
        "Giá khuyến mãi không vượt giá niêm yết.");
    if (id == null) {
      id = Db.id("BT");
      db.exec(
          "INSERT INTO"
              + " BienTheSanPham(MaBienThe,MaSanPham,MaQuanLyHangHoa,KichCo,TenMau,MaMauSac,GiaNiemYet)"
              + " VALUES(?,?,?,?,?,?,?)",
          id,
          product,
          b.sku(),
          b.size(),
          b.colorName(),
          b.colors(),
          b.price());
    }
    var existing = db.one(
        "SELECT MaBienThe,SoLuongTonKho FROM BienTheSanPham WHERE MaBienThe=? AND MaSanPham=? FOR UPDATE",
        id,
        product);
    int currentStock = ((Number) existing.get("SoLuongTonKho")).intValue();
    db.exec(
        "UPDATE BienTheSanPham SET"
            + " MaQuanLyHangHoa=?,KichCo=?,TenMau=?,MaMauSac=?,GiaNiemYet=?,GiaKhuyenMai=?,ViTriGiaKe=?,TrangThai=?"
            + " WHERE MaBienThe=?",
        b.sku(),
        b.size(),
        b.colorName(),
        b.colors(),
        b.price(),
        b.salePrice(),
        b.shelf(),
        b.status(),
        id);
    if (b.stock() != null && b.stock() != currentStock) {
      int delta = b.stock() - currentStock;
      inventory.move(
          id,
          delta,
          delta > 0 ? "NHAP_KHO_BO_SUNG" : "KIEM_KE_CAN_KHO",
          product,
          actor,
          "Cập nhật tồn kho từ quản trị sản phẩm");
    }
    db.audit(actor, "VARIANT_SAVE", id);
    return id;
  }

  /** Xóa SKU chưa phát sinh giao dịch hoặc chuyển NGUNG_BAN để bảo toàn lịch sử. */
  @Transactional
  public Map<String, Object> deleteVariant(String product, String variantId, String actor) {
    db.one("SELECT MaSanPham FROM SanPham WHERE MaSanPham=? FOR UPDATE", product);
    if (db.rows("SELECT MaBienThe FROM BienTheSanPham WHERE MaBienThe=? AND MaSanPham=? FOR UPDATE",
        variantId, product).isEmpty()) {
      return Map.of("deleted", false, "discontinued", false);
    }
    long refs =
        db.count("SELECT COUNT(*) FROM ChiTietDonHang WHERE MaBienThe=?", variantId)
            + db.count("SELECT COUNT(*) FROM PhienThuDoAo WHERE MaBienThe=?", variantId)
            + db.count("SELECT COUNT(*) FROM GoiYPhoiDo WHERE MaBienTheGoiY=?", variantId)
            + db.count("SELECT COUNT(*) FROM BienDongKho WHERE MaBienThe=?", variantId);
    if (refs == 0) {
      db.exec("DELETE FROM ChiTietGioHang WHERE MaBienThe=?", variantId);
      db.exec(
          "DELETE FROM BienTheSanPham WHERE MaBienThe=? AND MaSanPham=?", variantId, product);
      db.audit(actor, "VARIANT_DELETE", variantId);
      return Map.of("deleted", true, "discontinued", false);
    }
    db.exec(
        "UPDATE BienTheSanPham SET TrangThai='NGUNG_BAN' WHERE MaBienThe=? AND MaSanPham=?",
        variantId,
        product);
    db.audit(actor, "VARIANT_DISCONTINUE", variantId);
    return Map.of("deleted", false, "discontinued", true);
  }
}
