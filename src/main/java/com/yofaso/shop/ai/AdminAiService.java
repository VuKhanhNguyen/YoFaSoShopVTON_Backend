package com.yofaso.shop.ai;

import com.yofaso.shop.chat.OpenRouterClient;
import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.common.VietnameseLabels;
import com.yofaso.shop.order.StaffController;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.Normalizer;
import java.time.Instant;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.springframework.stereotype.Service;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Trợ lý AI vận hành nội bộ cho Chủ shop (dùng chung OpenRouterClient + fallback rule-based an toàn). */
@Service
public class AdminAiService {
  private static final long SUMMARY_CACHE_TTL_MS = 10 * 60 * 1000L;
  private static final Pattern JSON_BLOCK = Pattern.compile("\\{[\\s\\S]*\\}");
  private static final Pattern VARIANT_ID_TOKEN = Pattern.compile("\\bBT\\d{4,}\\b", Pattern.CASE_INSENSITIVE);
  private static final Pattern LEGACY_SKU_TOKEN = Pattern.compile("\\bSKU-[A-Z0-9-]+\\b", Pattern.CASE_INSENSITIVE);

  private final Db db;
  private final OpenRouterClient llm;
  private final StaffController staff;
  private final JsonMapper json;
  private final MediaService media;

  private volatile Map<String, Object> cachedExecutiveSummary;
  private volatile long cachedExecutiveAtMs = 0L;

  public AdminAiService(Db db, OpenRouterClient llm, StaffController staff, JsonMapper json) {
    this(db, llm, staff, json, null);
  }

  @org.springframework.beans.factory.annotation.Autowired
  public AdminAiService(
      Db db, OpenRouterClient llm, StaffController staff, JsonMapper json, MediaService media) {
    this.db = db;
    this.llm = llm;
    this.staff = staff;
    this.json = json;
    this.media = media;
  }

  public Map<String, Object> generateProductDescription(AdminAiController.DescriptionRequest req) {
    String name = safe(req.name(), "Sản phẩm thời trang YoFaSo");
    String material = safe(req.material(), "Chất liệu cao cấp thoáng mát");
    String category = safe(req.vtonCategory(), "upper_body");
    String fit = safe(req.fit(), "SUONG_VUA");
    String length = safe(req.length(), "AO_TIEU_CHUAN");
    String pattern = safe(req.pattern(), "VAI_TRON");
    String colors = safe(req.colors(), "");
    String gender = safe(req.gender(), "UNISEX");
    String styleHint = safe(req.styleHint(), "");

    String fitLabel = VietnameseLabels.label(fit);
    String lengthLabel = VietnameseLabels.label(length);
    String patternLabel = VietnameseLabels.label(pattern);
    String genderLabel = VietnameseLabels.label(gender);

    String defaultSheerness = inferSheerness(material);
    String defaultStretch = inferStretch(material);
    String defaultDesign = buildFallbackDesignOverview(name, category, fitLabel, lengthLabel, patternLabel, colors);
    String defaultFabricTraits = "Bề mặt mịn màng, thoáng khí, giữ nếp tốt suốt ngày dài.";
    String defaultMixOffice = buildFallbackMixOffice(category, gender);
    String defaultMixCasual = buildFallbackMixCasual(category, gender);
    String defaultCareWash = "Giặt tay hoặc giặt máy chế độ nhẹ với nước mát (dưới 30°C).";
    String defaultCareStore = "Không dùng chất tẩy mạnh; phơi nơi thoáng mát, tránh nắng gắt.";

    String systemPrompt =
        "Bạn là YoFi — biên tập viên thời trang chuyên nghiệp của thương hiệu YoFaSo Shop (Việt Nam). "
            + "Dựa ĐÚNG thông số sản phẩm được cung cấp (KHÔNG bịa chất liệu hay thông số không có, "
            + "KHÔNG viết mã enum chữ hoa có gạch dưới, KHÔNG dùng ký tự markdown như ** hay #, KHÔNG để nguyên ngoặc vuông hướng dẫn), "
            + "hãy viết nội dung tiếng Việt tinh tế để điền vào khung mô tả 5 phần chuẩn của YoFaSo Shop. "
            + "Trả về ĐÚNG một đối tượng JSON duy nhất theo schema: "
            + "{\"sheerness\": \"Độ xuyên thấu ngắn gọn (VD: Không xuyên thấu)\", "
            + "\"stretch\": \"Độ co giãn ngắn gọn (VD: Co giãn nhẹ / Không co giãn / Co giãn tốt)\", "
            + "\"designOverview\": \"1 đoạn văn 2-4 câu mô tả phom dáng, đường cắt, chi tiết cổ/tay áo, họa tiết và điểm nhấn nổi bật (tối đa 450 ký tự)\", "
            + "\"fabricTraits\": \"1-2 câu ngắn mô tả đặc tính và cảm giác mặc của chất liệu vải\", "
            + "\"mixOffice\": \"1 câu gợi ý phối đồ phong cách công sở / thanh lịch phù hợp giới tính và loại trang phục\", "
            + "\"mixCasual\": \"1 câu gợi ý phối đồ phong cách dạo phố / trẻ trung phù hợp giới tính và loại trang phục\", "
            + "\"careWash\": \"1 câu ngắn hướng dẫn giặt phù hợp chất liệu (VD: Giặt tay hoặc giặt máy chế độ nhẹ với nước mát dưới 30°C.)\", "
            + "\"careStore\": \"1 câu ngắn hướng dẫn bảo quản/phơi/ủi phù hợp chất liệu (VD: Không dùng chất tẩy mạnh; phơi nơi thoáng mát, tránh nắng gắt.)\"}";
    String userPrompt =
        String.format(
            "Tên sản phẩm: %s\nChất liệu: %s\nPhân loại VTON: %s\nPhom dáng: %s\nChiều dài: %s\nHọa tiết: %s\nBảng màu: %s\nGiới tính: %s\nGhi chú thêm: %s",
            name,
            material,
            VietnameseLabels.label(category),
            fitLabel,
            lengthLabel,
            patternLabel,
            colors,
            genderLabel,
            styleHint);

    var completion = callLlm(systemPrompt, userPrompt);
    if (completion.isPresent()) {
      var parsed = parseJsonObject(completion.get().content());
      if (parsed != null) {
        String rawDesc = cleanTemplateField(parsed.path("description").asText(""));
        String designOverview = cleanTemplateField(parsed.path("designOverview").asText(""));
        boolean hasStructured =
            !designOverview.isBlank()
                || !cleanTemplateField(parsed.path("fabricTraits").asText("")).isBlank()
                || !cleanTemplateField(parsed.path("mixOffice").asText("")).isBlank();

        if (hasStructured || !rawDesc.isBlank()) {
          String formatted;
          if (!hasStructured
              && rawDesc.contains("📌 THÔNG TIN SẢN PHẨM")
              && rawDesc.contains("✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT")) {
            formatted = rawDesc;
          } else {
            formatted =
                formatStructuredDescription(
                    name,
                    fitLabel,
                    safeField(parsed.path("sheerness").asText(""), defaultSheerness),
                    safeField(parsed.path("stretch").asText(""), defaultStretch),
                    !designOverview.isBlank() ? designOverview : (!rawDesc.isBlank() ? rawDesc : defaultDesign),
                    material,
                    safeField(parsed.path("fabricTraits").asText(""), defaultFabricTraits),
                    safeField(parsed.path("mixOffice").asText(""), defaultMixOffice),
                    safeField(parsed.path("mixCasual").asText(""), defaultMixCasual),
                    safeField(parsed.path("careWash").asText(""), defaultCareWash),
                    safeField(parsed.path("careStore").asText(""), defaultCareStore));
          }
          List<String> highlights = readStringList(parsed.get("highlights"), 4);
          return Map.of(
              "description", formatted,
              "highlights", highlights.isEmpty() ? defaultHighlights(material, fit, pattern) : highlights,
              "modelUsed", completion.get().modelUsed(),
              "usedRemote", true);
        }
      }
    }

    String desc =
        formatStructuredDescription(
            name,
            fitLabel,
            defaultSheerness,
            defaultStretch,
            defaultDesign,
            material,
            defaultFabricTraits,
            defaultMixOffice,
            defaultMixCasual,
            defaultCareWash,
            defaultCareStore);
    return Map.of(
        "description", desc,
        "highlights", defaultHighlights(material, fit, pattern),
        "modelUsed", "local-editorial-fallback",
        "usedRemote", false);
  }

  private static String formatStructuredDescription(
      String name,
      String fitLabel,
      String sheerness,
      String stretch,
      String designOverview,
      String material,
      String fabricTraits,
      String mixOffice,
      String mixCasual,
      String careWash,
      String careStore) {
    return String.join(
        "\n",
        "📌 THÔNG TIN SẢN PHẨM",
        "- Thương hiệu: YoFaSo Shop",
        "- Tên mẫu: " + name,
        "- Phom dáng (Fit): " + fitLabel,
        "- Độ xuyên thấu: " + sheerness,
        "- Độ co giãn: " + stretch,
        "",
        "✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT",
        designOverview,
        "",
        "🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI",
        "- Thành phần: " + material,
        "- Đặc tính: " + fabricTraits,
        "",
        "💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)",
        "- Phong cách công sở / thanh lịch: " + mixOffice,
        "- Phong cách dạo phố / trẻ trung: " + mixCasual,
        "",
        "🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN",
        "- " + careWash,
        "- " + careStore);
  }

  private static String inferSheerness(String material) {
    String lower = material.toLowerCase(Locale.ROOT);
    if (lower.contains("voan") || lower.contains("lưới") || lower.contains("ren") || lower.contains("organza")) {
      return "Hơi xuyên thấu nhẹ";
    }
    return "Không xuyên thấu";
  }

  private static String inferStretch(String material) {
    String lower = material.toLowerCase(Locale.ROOT);
    if (lower.contains("spandex") || lower.contains("elastane") || lower.contains("thun") || lower.contains("rib")) {
      return "Co giãn tốt";
    }
    if (lower.contains("linen") || lower.contains("lụa") || lower.contains("satin") || lower.contains("tweed") || lower.contains("kaki")) {
      return "Không co giãn";
    }
    return "Co giãn nhẹ";
  }

  private static String buildFallbackDesignOverview(
      String name, String category, String fitLabel, String lengthLabel, String patternLabel, String colors) {
    String catVn = switch (category) {
      case "lower_body" -> "thiết kế phần dưới tôn dáng";
      case "dress" -> "thiết kế đầm liền thanh lịch";
      default -> "thiết kế áo thời trang hiện đại";
    };
    String colorClause = colors.isBlank()
        ? ""
        : " Bảng màu tinh tế (" + colors + ") giúp dễ dàng kết hợp cùng nhiều trang phục sẵn có.";
    return String.format(
        "%s là %s mang dấu ấn tinh giản từ YoFaSo Shop với phom dáng %s, kiểu %s và bề mặt %s. "
            + "Đường cắt may gọn gàng, cân đối giúp tôn vóc dáng tự nhiên và giữ sự thoải mái trong suốt ngày dài.%s",
        name,
        catVn,
        fitLabel.toLowerCase(Locale.ROOT),
        lengthLabel.toLowerCase(Locale.ROOT),
        patternLabel.toLowerCase(Locale.ROOT),
        colorClause);
  }

  private static String buildFallbackMixOffice(String category, String gender) {
    boolean isMale = "NAM".equalsIgnoreCase(gender);
    return switch (category) {
      case "lower_body" -> isMale
          ? "Phối cùng áo sơ mi trơn hoặc áo polo gọn phom, thắt lưng da và giày tây thanh lịch."
          : "Phối cùng áo sơ mi lụa hoặc áo kiểu tối giản, khoác ngoài blazer và giày cao gót mũi nhọn.";
      case "dress" -> "Khoác ngoài blazer phom đứng, kết hợp túi xách cấu trúc và giày cao gót cho diện mạo chỉn chu.";
      default -> isMale
          ? "Phối cùng quần tây ống đứng, thắt lưng da và giày loafer hoặc oxford tạo phong thái lịch lãm."
          : "Phối cùng quần tây cạp cao, chân váy bút chì hoặc khoác ngoài blazer cho vẻ ngoài thanh lịch.";
    };
  }

  private static String buildFallbackMixCasual(String category, String gender) {
    boolean isMale = "NAM".equalsIgnoreCase(gender);
    return switch (category) {
      case "lower_body" -> isMale
          ? "Kết hợp cùng áo thun basic, áo khoác nhẹ và giày sneakers cho phong cách năng động hằng ngày."
          : "Kết hợp cùng áo thun ôm hoặc croptop tối giản và sneakers trắng tạo tổng thể trẻ trung.";
      case "dress" -> "Phối cùng áo cardigan mỏng, túi đeo vai nhỏ gọn và giày búp bê hoặc sneakers khi dạo phố.";
      default -> isMale
          ? "Kết hợp cùng quần jeans, quần kaki hoặc quần short và giày sneakers trắng cho phong cách trẻ trung."
          : "Kết hợp cùng quần jeans, chân váy chữ A và sneakers tạo phong cách năng động, hiện đại.";
    };
  }

  private static String cleanTemplateField(String raw) {
    if (raw == null) return "";
    String cleaned = raw.trim()
        .replace("**", "")
        .replaceAll("^[-•*]\\s+", "");
    return cleaned.trim();
  }

  private static String safeField(String raw, String fallback) {
    String cleaned = cleanTemplateField(raw);
    return cleaned.isBlank() ? fallback : cleaned;
  }

  public Map<String, Object> assistReview(String reviewId) {
    var row =
        db.one(
            "SELECT dg.MaDanhGia AS reviewId, dg.SoSao AS stars, dg.NoiDungBinhLuan AS comment,"
                + " dg.TrangThaiDuyet AS status, dg.HinhAnhThucTe AS photoKey,"
                + " s.TenSanPham AS productName, u.HoVaTen AS customerName"
                + " FROM DanhGiaSanPham dg"
                + " JOIN SanPham s ON s.MaSanPham = dg.MaSanPham"
                + " JOIN NguoiDung u ON u.MaNguoiDung = dg.MaNguoiDung"
                + " WHERE dg.MaDanhGia=?",
            reviewId.trim());
    int stars = ((Number) row.get("stars")).intValue();
    String comment = Db.text(row, "comment");
    String product = Db.text(row, "productName");
    String customer = Db.text(row, "customerName");
    String photoKey = Db.text(row, "photoKey");
    boolean hasPhoto = !photoKey.isBlank();

    String imageDataUrl = null;
    if (hasPhoto && media != null) {
      try {
        byte[] imgBytes = media.readReviewImage(photoKey);
        if (imgBytes != null && imgBytes.length > 0) {
          imageDataUrl = "data:image/png;base64," + Base64.getEncoder().encodeToString(imgBytes);
        }
      } catch (Exception ignored) {
        // Nếu tạm không đọc được ảnh, vẫn tiếp tục phân tích phần chữ và báo imageChecked=false
      }
    }

    List<String> localFlags = detectLocalReviewFlags(comment);

    String systemPrompt = imageDataUrl != null
        ? "Bạn là YoFi — trợ lý kiểm duyệt nội dung & CSKH của YoFaSo Shop. "
            + "Hãy kiểm tra ĐỒNG THỜI cả nội dung bình luận chữ VÀ ảnh đánh giá đính kèm: "
            + "phát hiện spam, ngôn từ tiêu cực, khiếu nại chất lượng, hoặc ảnh nhạy cảm / 18+ / khỏa thân / bạo lực / phản cảm / không liên quan sản phẩm thời trang "
            + "(kể cả khi lời bình luận chữ rất bình thường và lịch sự!). "
            + "Nếu ảnh có dấu hiệu nhạy cảm hoặc vi phạm, BẮT BUỘC đặt needsAttention=true và ghi rõ cảnh báo tiếng Việt vào flags để chủ shop ẩn vi phạm. "
            + "Đồng thời đề xuất 3 câu phản hồi ngắn gọn, lịch sự bằng tiếng Việt để chủ shop chọn duyệt (không tự động gửi). "
            + "Trả về ĐÚNG JSON: {\"sentiment\": \"TICH_CUC|TRUNG_LAP|TIEU_CUC\", \"flags\": [\"...\"], \"needsAttention\": true/false, \"suggestedReplies\": [\"câu 1\", \"câu 2\", \"câu 3\"]}"
        : "Bạn là YoFi — trợ lý CSKH của YoFaSo Shop. Hãy đánh giá sắc thái bình luận, phát hiện dấu hiệu spam/ngôn từ tiêu cực/khiếu nại chất lượng, "
            + "và đề xuất 3 câu phản hồi ngắn gọn, lịch sự bằng tiếng Việt để chủ shop chọn duyệt (không tự động gửi). "
            + "Trả về ĐÚNG JSON: {\"sentiment\": \"TICH_CUC|TRUNG_LAP|TIEU_CUC\", \"flags\": [\"...\"], \"needsAttention\": true/false, \"suggestedReplies\": [\"câu 1\", \"câu 2\", \"câu 3\"]}";
    String userPrompt =
        String.format(
            "Khách hàng: %s\nSản phẩm: %s\nSố sao: %d/5\nNội dung đánh giá: \"%s\"%s",
            customer,
            product,
            stars,
            comment,
            imageDataUrl != null ? "\n[Có ảnh đánh giá đính kèm — hãy kiểm duyệt kỹ nội dung hình ảnh]" : "");

    var completion = callLlm(systemPrompt, userPrompt, imageDataUrl);
    if (completion.isPresent()) {
      var parsed = parseJsonObject(completion.get().content());
      if (parsed != null && parsed.has("suggestedReplies")) {
        List<String> replies = readStringList(parsed.get("suggestedReplies"), 3);
        if (!replies.isEmpty()) {
          String sentiment = parsed.path("sentiment").asText(stars >= 4 ? "TICH_CUC" : stars == 3 ? "TRUNG_LAP" : "TIEU_CUC");
          var mergedFlags = new LinkedHashSet<>(localFlags);
          mergedFlags.addAll(readStringList(parsed.get("flags"), 5));
          boolean needsAttention = parsed.path("needsAttention").asBoolean(stars <= 2 || !mergedFlags.isEmpty());
          var out = new LinkedHashMap<String, Object>();
          out.put("reviewId", reviewId);
          out.put("sentiment", sentiment);
          out.put("flags", new ArrayList<>(mergedFlags));
          out.put("needsAttention", needsAttention);
          out.put("suggestedReplies", replies);
          out.put("hasPhoto", hasPhoto);
          out.put("imageChecked", imageDataUrl != null);
          out.put("modelUsed", completion.get().modelUsed());
          out.put("usedRemote", true);
          return out;
        }
      }
    }

    String sentiment = stars >= 4 ? "TICH_CUC" : stars == 3 ? "TRUNG_LAP" : "TIEU_CUC";
    boolean needsAttention = stars <= 2 || !localFlags.isEmpty();
    List<String> fallbackReplies =
        stars >= 4
            ? List.of(
                "YoFaSo cảm ơn " + customer + " đã yêu thích " + product + "! Rất mong được đồng hành cùng bạn trong những set đồ tiếp theo.",
                "Cảm ơn bạn đã dành đánh giá " + stars + " sao cho YoFaSo. Đừng quên dùng tính năng AI VTON để phối thêm các món mới nhé!",
                "YoFaSo rất vui vì sản phẩm làm bạn hài lòng. Cảm ơn bạn đã tin tưởng lựa chọn shop!")
            : List.of(
                "YoFaSo chân thành xin lỗi " + customer + " vì trải nghiệm chưa trọn vẹn với " + product + ". Shop đã ghi nhận và xin phép nhắn tin trực tiếp để hỗ trợ đổi trả/khắc phục ngay cho bạn ạ.",
                "Cảm ơn góp ý thẳng thắn của bạn về " + product + ". Bạn vui lòng nhắn Live Chat hoặc hotline 0795 605 214 để YoFaSo hỗ trợ đổi size/đổi sản phẩm trong 14 ngày hoàn toàn miễn phí nhé.");
    var fallback = new LinkedHashMap<String, Object>();
    fallback.put("reviewId", reviewId);
    fallback.put("sentiment", sentiment);
    fallback.put("flags", localFlags);
    fallback.put("needsAttention", needsAttention);
    fallback.put("suggestedReplies", fallbackReplies);
    fallback.put("hasPhoto", hasPhoto);
    fallback.put("imageChecked", false);
    fallback.put("modelUsed", "local-policy-fallback");
    fallback.put("usedRemote", false);
    return fallback;
  }

  public Map<String, Object> suggestChatReplies(String customerId) {
    var customer =
        db.one(
            "SELECT MaNguoiDung AS userId, HoVaTen AS fullName, HangThanhVien AS membership"
                + " FROM NguoiDung WHERE MaNguoiDung=?",
            customerId.trim());
    var messages =
        db.rows(
            "SELECT VaiTroNguoiGui AS sender, NoiDung AS content, ThoiGianGui AS sentAt"
                + " FROM TinNhanTrucTuyen"
                + " WHERE MaNguoiDung=? AND KenhTroChuyen='CHU_SHOP'"
                + " ORDER BY ThoiGianGui DESC LIMIT 8",
            customerId.trim());
    Collections.reverse(messages);

    var recentOrder =
        db.rows(
            "SELECT MaDonHang AS orderId, TrangThaiDonHang AS status, TrangThaiThanhToan AS paymentStatus"
                + " FROM DonHang WHERE MaNguoiDung=? ORDER BY NgayTao DESC LIMIT 1",
            customerId.trim());
    var recentVton =
        db.rows(
            "SELECT p.MaPhienThuDo AS sessionId, s.TenSanPham AS productName, p.DiemTongThe AS score"
                + " FROM PhienThuDoAo p JOIN BienTheSanPham b ON b.MaBienThe=p.MaBienThe"
                + " JOIN SanPham s ON s.MaSanPham=b.MaSanPham"
                + " WHERE p.MaNguoiDung=? ORDER BY p.ThoiGianKhoiTao DESC LIMIT 1",
            customerId.trim());

    StringBuilder convo = new StringBuilder();
    for (var m : messages) {
      convo.append(VietnameseLabels.label(Db.text(m, "sender"))).append(": ").append(Db.text(m, "content")).append("\n");
    }
    String recentStatusVn = recentOrder.isEmpty() ? "" : VietnameseLabels.label(recentOrder.getFirst().get("status"));
    String recentPaymentVn = recentOrder.isEmpty() ? "" : VietnameseLabels.label(recentOrder.getFirst().get("paymentStatus"));
    String orderCtx = recentOrder.isEmpty()
        ? "Chưa có đơn hàng gần đây"
        : "Đơn gần nhất #" + recentOrder.getFirst().get("orderId") + " (" + recentStatusVn + ", " + recentPaymentVn + ")";
    String vtonCtx = recentVton.isEmpty()
        ? "Chưa có phiên thử đồ VTON"
        : "Phiên VTON gần nhất #" + recentVton.getFirst().get("sessionId") + " thử " + recentVton.getFirst().get("productName") + " (điểm " + recentVton.getFirst().get("score") + ")";

    String systemPrompt =
        "Bạn là YoFi — trợ lý gợi ý trả lời nhanh cho Chủ shop YoFaSo trong khung Live Chat CSKH. "
            + "Dựa vào lịch sử hội thoại và ngữ cảnh đơn hàng/VTON, hãy tóm tắt ý định khách hàng (1 câu ngắn) và đề xuất 3 câu trả lời tiếng Việt lịch sự, thực tế (mỗi câu <= 180 ký tự, không viết mã enum chữ hoa có gạch dưới) để Chủ shop bấm chèn vào ô nhập. "
            + "Trả về ĐÚNG JSON: {\"intentSummary\": \"...\", \"suggestedReplies\": [\"...\", \"...\", \"...\"]}";
    String userPrompt =
        String.format(
            "Khách: %s (Hạng %s)\nNgữ cảnh đơn: %s\nNgữ cảnh VTON: %s\nHội thoại gần nhất:\n%s",
            Db.text(customer, "fullName"),
            VietnameseLabels.label(Db.text(customer, "membership")),
            orderCtx,
            vtonCtx,
            convo.isEmpty() ? "(Khách vừa mở khung chat)" : convo.toString());

    var completion = callLlm(systemPrompt, userPrompt);
    if (completion.isPresent()) {
      var parsed = parseJsonObject(completion.get().content());
      if (parsed != null && parsed.has("suggestedReplies")) {
        List<String> replies = readStringList(parsed.get("suggestedReplies"), 3);
        if (!replies.isEmpty()) {
          return Map.of(
              "customerId", customerId,
              "intentSummary", parsed.path("intentSummary").asText("Hỗ trợ tư vấn đơn hàng và phối đồ"),
              "suggestedReplies", replies,
              "modelUsed", completion.get().modelUsed(),
              "usedRemote", true);
        }
      }
    }

    String fullName = Db.text(customer, "fullName");
    return Map.of(
        "customerId", customerId,
        "intentSummary", orderCtx + " · " + vtonCtx,
        "suggestedReplies", List.of(
            "Chào " + fullName + ", YoFaSo đã tiếp nhận tin nhắn của bạn! Bạn cần shop kiểm tra size, phối đồ VTON hay tình trạng đơn hàng ạ?",
            recentOrder.isEmpty()
                ? "Bạn có thể dùng tính năng AI VTON thử trực tiếp trên app, shop hỗ trợ đổi size miễn phí trong 14 ngày ạ."
                : "Shop đã kiểm tra đơn #" + recentOrder.getFirst().get("orderId") + " của bạn, hiện trạng thái là " + recentStatusVn.toLowerCase(Locale.ROOT) + ". Shop sẽ theo dõi sát để giao sớm nhất ạ!",
            "Nếu bạn ghé showroom thử trực tiếp, chỉ cần đọc mã phiên VTON hoặc SĐT tại quầy để thu ngân lấy đúng kệ hàng cho bạn nhé!"),
        "modelUsed", "local-cs-fallback",
        "usedRemote", false);
  }

  public Map<String, Object> executiveSummary(boolean forceRefresh) {
    long now = System.currentTimeMillis();
    if (!forceRefresh && cachedExecutiveSummary != null && (now - cachedExecutiveAtMs) < SUMMARY_CACHE_TTL_MS) {
      var copy = new LinkedHashMap<>(cachedExecutiveSummary);
      copy.put("cached", true);
      return copy;
    }

    var finance = staff.financeReport();
    var lowStock =
        db.rows(
            "SELECT b.MaBienThe AS variantId, b.MaSanPham AS productId, b.MaQuanLyHangHoa AS sku,"
                + " b.KichCo AS size, b.TenMau AS colorName, b.SoLuongTonKho AS stock, b.ViTriGiaKe AS shelf,"
                + " p.TenSanPham AS productName, d.MaDanhMuc AS categoryId, d.TenDanhMuc AS categoryName, d.MaDanhMucCha AS parentCategoryId"
                + " FROM BienTheSanPham b"
                + " JOIN SanPham p ON p.MaSanPham = b.MaSanPham"
                + " LEFT JOIN DanhMuc d ON d.MaDanhMuc = p.MaDanhMuc"
                + " WHERE p.TrangThaiSanPham = 'DANG_KINH_DOANH' AND b.TrangThai <> 'NGUNG_BAN'"
                + "   AND UPPER(p.TenSanPham) NOT LIKE '%FIXTURE%'"
                + "   AND UPPER(COALESCE(b.MaQuanLyHangHoa, '')) NOT LIKE 'TEST-%'"
                + "   AND b.SoLuongTonKho <= 5"
                + " ORDER BY b.SoLuongTonKho ASC, b.MaBienThe ASC LIMIT 10");
    long totalLowStockCount =
        db.count(
            "SELECT COUNT(*) FROM BienTheSanPham b JOIN SanPham p ON p.MaSanPham = b.MaSanPham"
                + " WHERE p.TrangThaiSanPham = 'DANG_KINH_DOANH' AND b.TrangThai <> 'NGUNG_BAN'"
                + "   AND UPPER(p.TenSanPham) NOT LIKE '%FIXTURE%'"
                + "   AND UPPER(COALESCE(b.MaQuanLyHangHoa, '')) NOT LIKE 'TEST-%'"
                + "   AND b.SoLuongTonKho <= 5");
    var vton = staff.vtonReport(30);
    long pendingReviews = db.count("SELECT COUNT(*) FROM DanhGiaSanPham WHERE TrangThaiDuyet='CHO_DUYET'");
    long pendingShifts = db.count("SELECT COUNT(*) FROM CaLamViecThuNgan WHERE TrangThaiCa='DA_DONG_CHO_DUYET'");
    long pendingOrders = db.count("SELECT COUNT(*) FROM DonHang WHERE TrangThaiDonHang='CHO_XAC_NHAN'");

    BigDecimal completedRevenue =
        Db.money(
            db.one(
                "SELECT COALESCE(SUM(COALESCE(ct.subtotal,0) + d.PhiVanChuyen - d.TienGiamGia), 0) AS total"
                    + " FROM DonHang d LEFT JOIN (SELECT MaDonHang, SUM(SoLuong * DonGiaLucDatHang) AS subtotal FROM ChiTietDonHang GROUP BY MaDonHang) ct ON ct.MaDonHang = d.MaDonHang"
                    + " WHERE d.TrangThaiDonHang='HOAN_TAT'"),
            "total");

    Map<String, String> skuReplacements = new HashMap<>();
    StringBuilder lowStockText = new StringBuilder();
    for (var item : lowStock) {
      String yfsSku = resolveStandardYfsSku(item);
      String rawVarId = Db.text(item, "variantId");
      String rawSku = Db.text(item, "sku");
      if (!rawVarId.isBlank()) skuReplacements.put(rawVarId.toUpperCase(Locale.ROOT), yfsSku);
      if (!rawSku.isBlank()) skuReplacements.put(rawSku.toUpperCase(Locale.ROOT), yfsSku);
      String shelf = Db.text(item, "shelf");
      lowStockText.append(String.format(
          "- Mã SKU %s (%s - màu %s, size %s): còn %s chiếc (kệ %s)\n",
          yfsSku,
          Db.text(item, "productName"),
          Db.text(item, "colorName"),
          Db.text(item, "size"),
          item.getOrDefault("stock", 0),
          shelf.isBlank() ? "Chưa xếp kệ" : shelf));
    }

    long totalOrdersNum = finance.get("totalOrders") instanceof Number n ? n.longValue() : 0L;
    long completedOrdersNum = finance.get("completedOrders") instanceof Number n ? n.longValue() : 0L;
    String completionRate = totalOrdersNum > 0
        ? BigDecimal.valueOf(completedOrdersNum * 100.0 / totalOrdersNum).setScale(1, RoundingMode.HALF_UP).toPlainString()
        : "0";

    String systemPrompt =
        "Bạn là YoFi — trợ lý vận hành bán lẻ AI cho YoFaSo Shop. "
            + "Dựa CHÍNH XÁC vào số liệu thật được cung cấp (không bịa thêm con số), hãy tóm tắt tình hình kinh doanh và đưa ra hành động ưu tiên bằng tiếng Việt. "
            + "QUY TẮC MÃ HÀNG BẮT BUỘC: Chỉ được phép gọi tên mặt hàng bằng mã SKU chuẩn định dạng 'YFS-...' đúng như danh sách cung cấp. "
            + "TUYỆT ĐỐI CẤM hiển thị mã biến thể nội bộ dạng 'BT00000...' (ví dụ BT00000681) hoặc mã cũ dạng 'SKU-...'. "
            + "Phân biệt chính xác 'Tỉ lệ đơn hoàn tất' và 'Tỉ lệ đơn trả/hoàn hàng' (không đánh đồng hai chỉ số này). "
            + "Trả về ĐÚNG JSON: {\"summaryBullets\": [\"3-5 gạch đầu dòng súc tích\"], \"urgentAlerts\": [\"các việc cần xử lý ngay\"], \"inventoryActions\": [\"khuyến nghị nhập/cân kho\"]}";
    String userPrompt =
        String.format(
            "Tổng doanh thu hoàn tất: %s VND\n"
                + "Tổng đơn: %s (Đơn hoàn tất: %s — tỉ lệ hoàn tất %s%% | Đơn trả hàng: %s — tỉ lệ đơn trả/hoàn hàng %s%%)\n"
                + "Đơn chờ xác nhận: %d | Đánh giá chờ duyệt: %d | Ca POS chờ duyệt: %d\n"
                + "AI VTON 30 ngày: %s phiên (%s thành công, điểm TB %s)\n"
                + "Tổng số SKU đang bán có tồn kho thấp (<=5): %d SKU. Danh sách ưu tiên:\n%s",
            completedRevenue.setScale(0, RoundingMode.HALF_UP),
            finance.get("totalOrders"),
            finance.get("completedOrders"),
            completionRate,
            finance.get("returnedOrders"),
            finance.get("returnRate"),
            pendingOrders,
            pendingReviews,
            pendingShifts,
            vton.get("totalSessions"),
            vton.get("completedSessions"),
            vton.get("avgScore"),
            totalLowStockCount,
            lowStockText.isEmpty() ? "(Không có SKU nào dưới ngưỡng 5)" : lowStockText.toString());

    Map<String, Object> result;
    var completion = callLlm(systemPrompt, userPrompt);
    if (completion.isPresent()) {
      var parsed = parseJsonObject(completion.get().content());
      if (parsed != null && parsed.has("summaryBullets")) {
        List<String> bullets = sanitizeSkuList(readStringList(parsed.get("summaryBullets"), 5), skuReplacements);
        if (!bullets.isEmpty()) {
          result = new LinkedHashMap<>();
          result.put("generatedAt", Instant.now().toString());
          result.put("summaryBullets", bullets);
          result.put("urgentAlerts", sanitizeSkuList(readStringList(parsed.get("urgentAlerts"), 5), skuReplacements));
          result.put("inventoryActions", sanitizeSkuList(readStringList(parsed.get("inventoryActions"), 5), skuReplacements));
          result.put("lowStockCount", totalLowStockCount);
          result.put("pendingReviews", pendingReviews);
          result.put("pendingShifts", pendingShifts);
          result.put("pendingOrders", pendingOrders);
          result.put("modelUsed", completion.get().modelUsed());
          result.put("usedRemote", true);
          result.put("cached", false);
          cachedExecutiveSummary = result;
          cachedExecutiveAtMs = now;
          return result;
        }
      }
    }

    var bullets = new ArrayList<String>();
    bullets.add("Doanh thu hoàn tất ghi nhận " + completedRevenue.setScale(0, RoundingMode.HALF_UP) + "đ trên " + finance.get("completedOrders") + "/" + finance.get("totalOrders") + " đơn hàng (tỉ lệ hoàn tất " + completionRate + "%, tỉ lệ trả hàng " + finance.get("returnRate") + "%).");
    bullets.add("Phòng thử đồ AI VTON 30 ngày đạt " + vton.get("completedSessions") + "/" + vton.get("totalSessions") + " phiên thành công, điểm thẩm mỹ trung bình " + vton.get("avgScore") + "/100.");
    bullets.add("Hiện có " + totalLowStockCount + " SKU đang kinh doanh chạm ngưỡng tồn kho thấp (<= 5 chiếc) cần lên kế hoạch nhập bổ sung.");

    var alerts = new ArrayList<String>();
    if (pendingOrders > 0) alerts.add("Có " + pendingOrders + " đơn hàng online đang chờ xác nhận/đối soát.");
    if (pendingReviews > 0) alerts.add("Có " + pendingReviews + " đánh giá khách hàng đang chờ duyệt hiển thị.");
    if (pendingShifts > 0) alerts.add("Có " + pendingShifts + " ca làm việc POS đã kết ca chờ chủ shop phê duyệt két tiền.");
    if (alerts.isEmpty()) alerts.add("Không có đầu việc tồn đọng khẩn cấp tại thời điểm kiểm tra.");

    var invActions = new ArrayList<String>();
    for (int i = 0; i < Math.min(3, lowStock.size()); i++) {
      var item = lowStock.get(i);
      invActions.add("Ưu tiên nhập bổ sung mã SKU " + resolveStandardYfsSku(item) + " (tồn hiện tại: " + item.getOrDefault("stock", 0) + " chiếc).");
    }
    if (invActions.isEmpty()) {
      invActions.add("Tồn kho các SKU hiện ổn định trên ngưỡng cảnh báo 5 sản phẩm.");
    }

    result = new LinkedHashMap<>();
    result.put("generatedAt", Instant.now().toString());
    result.put("summaryBullets", bullets);
    result.put("urgentAlerts", alerts);
    result.put("inventoryActions", invActions);
    result.put("lowStockCount", totalLowStockCount);
    result.put("pendingReviews", pendingReviews);
    result.put("pendingShifts", pendingShifts);
    result.put("pendingOrders", pendingOrders);
    result.put("modelUsed", "local-kpi-summary");
    result.put("usedRemote", false);
    result.put("cached", false);
    cachedExecutiveSummary = result;
    cachedExecutiveAtMs = now;
    return result;
  }

  private Optional<OpenRouterClient.CompletionResult> callLlm(String systemPrompt, String userPrompt) {
    return callLlm(systemPrompt, userPrompt, null);
  }

  private Optional<OpenRouterClient.CompletionResult> callLlm(
      String systemPrompt, String userPrompt, String imageDataUrl) {
    if (llm == null || !llm.isConfigured()) return Optional.empty();
    try {
      List<Map<String, Object>> messages =
          List.of(
              Map.of("role", "system", "content", systemPrompt),
              Map.of("role", "user", "content", userPrompt));
      return llm.complete(messages, imageDataUrl);
    } catch (Exception ignored) {
      return Optional.empty();
    }
  }

  private JsonNode parseJsonObject(String raw) {
    if (raw == null || raw.isBlank()) return null;
    try {
      Matcher m = JSON_BLOCK.matcher(raw);
      if (m.find()) {
        return json.readTree(m.group());
      }
      return json.readTree(raw);
    } catch (Exception ignored) {
      return null;
    }
  }

  private static List<String> readStringList(JsonNode node, int max) {
    if (node == null || !node.isArray()) return List.of();
    var out = new ArrayList<String>();
    for (JsonNode item : node) {
      String text = item.asText("").trim();
      if (!text.isBlank()) out.add(text);
      if (out.size() >= max) break;
    }
    return out;
  }

  private List<String> sanitizeSkuList(List<String> lines, Map<String, String> knownMap) {
    if (lines == null || lines.isEmpty()) return List.of();
    var out = new ArrayList<String>(lines.size());
    for (String line : lines) {
      out.add(sanitizeSkuText(line, knownMap));
    }
    return out;
  }

  /** Cấm tuyệt đối mã biến thể BT00000{nn} hoặc mã cũ SKU-... lọt ra giao diện tóm tắt AI. */
  String sanitizeSkuText(String text, Map<String, String> knownMap) {
    if (text == null || text.isBlank()) return "";
    String cleaned = text;
    cleaned = replacePatternTokens(cleaned, VARIANT_ID_TOKEN, knownMap, true);
    cleaned = replacePatternTokens(cleaned, LEGACY_SKU_TOKEN, knownMap, false);
    return cleaned.replaceAll("\\(\\s*,\\s*", "(").replaceAll(",\\s*\\)", ")").replaceAll("\\(\\s*\\)", "").replaceAll(" {2,}", " ").trim();
  }

  private String replacePatternTokens(String input, Pattern pattern, Map<String, String> knownMap, boolean isVariantId) {
    Matcher m = pattern.matcher(input);
    StringBuilder sb = new StringBuilder();
    while (m.find()) {
      String token = m.group();
      String key = token.toUpperCase(Locale.ROOT);
      String replacement = knownMap.get(key);
      if (replacement == null) {
        var rows =
            db.rows(
                "SELECT b.MaBienThe AS variantId, b.MaSanPham AS productId, b.MaQuanLyHangHoa AS sku,"
                    + " b.KichCo AS size, b.TenMau AS colorName, p.TenSanPham AS productName,"
                    + " d.MaDanhMuc AS categoryId, d.TenDanhMuc AS categoryName, d.MaDanhMucCha AS parentCategoryId"
                    + " FROM BienTheSanPham b JOIN SanPham p ON p.MaSanPham = b.MaSanPham"
                    + " LEFT JOIN DanhMuc d ON d.MaDanhMuc = p.MaDanhMuc"
                    + " WHERE UPPER(b.MaBienThe) = ? OR UPPER(b.MaQuanLyHangHoa) = ? LIMIT 1",
                key,
                key);
        if (!rows.isEmpty()) {
          replacement = resolveStandardYfsSku(rows.getFirst());
          knownMap.put(key, replacement);
        } else if (isVariantId) {
          replacement = "mã SKU tương ứng";
        } else {
          replacement = key.replaceFirst("^SKU-", "YFS-");
        }
      }
      m.appendReplacement(sb, Matcher.quoteReplacement(replacement));
    }
    m.appendTail(sb);
    return sb.toString();
  }

  static String resolveStandardYfsSku(Map<String, Object> item) {
    String rawSku = Db.text(item, "sku").trim().toUpperCase(Locale.ROOT);
    if (rawSku.startsWith("YFS-")) {
      return rawSku;
    }
    String catId = Db.text(item, "categoryId");
    String parentCatId = Db.text(item, "parentCategoryId");
    String catName = Db.text(item, "categoryName");
    String prodName = Db.text(item, "productName");
    boolean isMale =
        "DM000001".equals(catId)
            || "DM000001".equals(parentCatId)
            || stripAccents(catName + " " + prodName).toLowerCase(Locale.ROOT).matches(".*\\bnam\\b.*");
    String genderCode = isMale ? "M" : "W";

    String catWithoutGender = catName.replaceAll("(?i)\\s+(nam|nữ|nu)\\s*$", "").trim();
    String asciiCat = stripAccents(catWithoutGender.isBlank() ? catName : catWithoutGender).toUpperCase(Locale.ROOT);
    StringBuilder dm = new StringBuilder();
    for (String w : asciiCat.split("[^A-Z0-9]+")) {
      if (!w.isBlank()) dm.append(w.charAt(0));
    }
    String dmCode = dm.isEmpty() ? "SP" : dm.toString();

    String productId = Db.text(item, "productId");
    Matcher digits = Pattern.compile("\\d+").matcher(productId);
    String seq = "000";
    if (digits.find()) {
      seq = String.format("%03d", Integer.parseInt(digits.group()));
    }

    String colorToken = stripAccents(Db.text(item, "colorName")).toUpperCase(Locale.ROOT).replaceAll("[^A-Z0-9]+", "");
    if (colorToken.isBlank()) colorToken = "DEF";
    if (colorToken.length() > 15) colorToken = colorToken.substring(0, 15);

    String sizeToken = stripAccents(Db.text(item, "size")).toUpperCase(Locale.ROOT).replaceAll("[^A-Z0-9]+", "");
    if (sizeToken.isBlank()) sizeToken = "M";
    if (sizeToken.length() > 10) sizeToken = sizeToken.substring(0, 10);

    return String.format("YFS-%s-%s-%s-%s-%s", genderCode, dmCode, seq, colorToken, sizeToken);
  }

  private static String stripAccents(String input) {
    if (input == null) return "";
    return Normalizer.normalize(input, Normalizer.Form.NFD)
        .replaceAll("\\p{M}+", "")
        .replace('đ', 'd')
        .replace('Đ', 'D');
  }

  private static List<String> defaultHighlights(String material, String fit, String pattern) {
    return List.of(
        "Chất liệu: " + material,
        "Phom dáng chuẩn (" + VietnameseLabels.label(fit).toLowerCase(Locale.ROOT) + "), họa tiết " + VietnameseLabels.label(pattern).toLowerCase(Locale.ROOT),
        "Hỗ trợ ướm thử ảo AI VTON và chấm điểm phối đồ 40/40/20",
        "Đổi trả linh hoạt trong 14 ngày tại toàn hệ thống YoFaSo");
  }

  private static List<String> detectLocalReviewFlags(String comment) {
    if (comment == null || comment.isBlank()) return List.of();
    String lower = comment.toLowerCase(Locale.ROOT);
    var flags = new ArrayList<String>();
    if (lower.contains("http://") || lower.contains("https://") || lower.contains("zalo.me") || lower.contains("t.me")) {
      flags.add("Chứa liên kết ngoài / nghi vấn spam quảng cáo");
    }
    if (lower.contains("lừa đảo") || lower.contains("rác") || lower.contains("tệ hại") || lower.contains("rách") || lower.contains("lỗi nặng")) {
      flags.add("Cảnh báo phản hồi tiêu cực / cần CSKH xử lý gấp");
    }
    if (lower.matches(".*\\b0\\d{9,10}\\b.*")) {
      flags.add("Chứa số điện thoại cá nhân trong bình luận công khai");
    }
    return flags;
  }

  private static String safe(String s, String fallback) {
    return s == null || s.isBlank() ? fallback : s.trim();
  }
}
