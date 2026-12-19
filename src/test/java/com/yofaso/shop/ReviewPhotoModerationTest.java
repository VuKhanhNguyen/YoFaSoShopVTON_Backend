package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.ai.AdminAiService;
import com.yofaso.shop.ai.MediaService;
import com.yofaso.shop.chat.OpenRouterClient;
import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.notification.NotificationService;
import com.yofaso.shop.order.InteractionController;
import com.yofaso.shop.order.StaffController;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.authentication.TestingAuthenticationToken;
import org.springframework.security.core.Authentication;
import tools.jackson.databind.json.JsonMapper;

class ReviewPhotoModerationTest {

  private static Authentication auth(String userId, String role) {
    return new TestingAuthenticationToken(userId, "N/A", role);
  }

  @Test
  void reviewMultipartAcceptsBothFileAndLegacyPhotoFieldNames() throws Exception {
    var db = mock(Db.class);
    var media = mock(MediaService.class);
    var notifications = mock(NotificationService.class);
    when(db.one(contains("FROM ChiTietDonHang"), anyString(), eq("ND00000005")))
        .thenReturn(Map.of("MaSanPham", "SP00000001", "TenSanPham", "Áo Sơ Mi Cổ Nơ"));
    when(db.count(contains("FROM DanhGiaSanPham"), anyString())).thenReturn(0L);
    when(media.saveReviewImage(eq("SP00000001"), anyString(), any(byte[].class)))
        .thenReturn("reviews/SP00000001/DG00000001--abcdef123456.png");

    var controller = new InteractionController(db, media, notifications);
    byte[] fakePng = new byte[] {(byte) 0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4};

    // 1. Standard field name "file"
    var filePart = new MockMultipartFile("file", "review.png", "image/png", fakePng);
    var resFile = controller.reviewMultipart(
        auth("ND00000005", "ROLE_CUSTOMER"), "CTDH000001", 5, "Áo đẹp lắm!", filePart, null);
    assertNotNull(resFile.get("photoUrl"));
    assertTrue(String.valueOf(resFile.get("photoUrl")).startsWith("/api/v1/reviews/"));

    // 2. Legacy APK field name "photo"
    var photoPart = new MockMultipartFile("photo", "review.jpg", "image/jpeg", fakePng);
    var resPhoto = controller.reviewMultipart(
        auth("ND00000005", "ROLE_CUSTOMER"), "CTDH000002", 5, "Đồ đẹp á shop!", null, photoPart);
    assertNotNull(resPhoto.get("photoUrl"));
    assertTrue(String.valueOf(resPhoto.get("photoUrl")).startsWith("/api/v1/reviews/"));

    verify(media, times(2)).saveReviewImage(eq("SP00000001"), anyString(), any(byte[].class));
  }

  @Test
  void reviewImageAccessControlProtectsPendingAndHiddenReviews() {
    var db = mock(Db.class);
    var media = mock(MediaService.class);
    var notifications = mock(NotificationService.class);
    byte[] png = new byte[] {1, 2, 3, 4};
    when(media.readReviewImage("reviews/SP1/DG1--abc.png")).thenReturn(png);

    var controller = new InteractionController(db, media, notifications);

    // CHO_DUYET: Admin & owner allowed; other customer & guest blocked (404)
    when(db.one(contains("FROM DanhGiaSanPham"), eq("DG00000001")))
        .thenReturn(Map.of(
            "MaNguoiDung", "ND00000005",
            "HinhAnhThucTe", "reviews/SP1/DG1--abc.png",
            "TrangThaiDuyet", "CHO_DUYET"));
    assertEquals(200, controller.reviewImage(auth("AD00000001", "ROLE_SHOP_ADMIN"), "DG00000001").getStatusCode().value());
    assertEquals(200, controller.reviewImage(auth("ND00000005", "ROLE_CUSTOMER"), "DG00000001").getStatusCode().value());
    assertThrows(Problem.class, () -> controller.reviewImage(auth("ND00000099", "ROLE_CUSTOMER"), "DG00000001"));
    assertThrows(Problem.class, () -> controller.reviewImage(null, "DG00000001"));

    // DA_AN_VI_PHAM: Only Admin allowed; author & public blocked (404)
    when(db.one(contains("FROM DanhGiaSanPham"), eq("DG00000002")))
        .thenReturn(Map.of(
            "MaNguoiDung", "ND00000005",
            "HinhAnhThucTe", "reviews/SP1/DG1--abc.png",
            "TrangThaiDuyet", "DA_AN_VI_PHAM"));
    assertEquals(200, controller.reviewImage(auth("AD00000001", "ROLE_SHOP_ADMIN"), "DG00000002").getStatusCode().value());
    assertThrows(Problem.class, () -> controller.reviewImage(auth("ND00000005", "ROLE_CUSTOMER"), "DG00000002"));
    assertThrows(Problem.class, () -> controller.reviewImage(null, "DG00000002"));

    // DA_HIEN_THI: Public allowed
    when(db.one(contains("FROM DanhGiaSanPham"), eq("DG00000003")))
        .thenReturn(Map.of(
            "MaNguoiDung", "ND00000005",
            "HinhAnhThucTe", "reviews/SP1/DG1--abc.png",
            "TrangThaiDuyet", "DA_HIEN_THI"));
    assertEquals(200, controller.reviewImage(null, "DG00000003").getStatusCode().value());
  }

  @Test
  @SuppressWarnings("unchecked")
  void assistReviewSendsAttachedPhotoToVisionLlmForModeration() {
    var db = mock(Db.class);
    var llm = mock(OpenRouterClient.class);
    var staff = mock(StaffController.class);
    var media = mock(MediaService.class);

    when(db.one(contains("FROM DanhGiaSanPham"), eq("DG00000010")))
        .thenReturn(Map.of(
            "reviewId", "DG00000010",
            "stars", 5,
            "comment", "Đồ đẹp á shop, lần sau sẽ ủng hộ tiếp!",
            "status", "CHO_DUYET",
            "photoKey", "reviews/SP1/DG10--abc.png",
            "productName", "Áo Sơ Mi Cổ Nơ",
            "customerName", "KhanhDev"));
    when(media.readReviewImage("reviews/SP1/DG10--abc.png")).thenReturn(new byte[] {9, 8, 7, 6});
    when(llm.isConfigured()).thenReturn(true);
    when(llm.complete(anyList(), argThat(img -> img != null && img.startsWith("data:image/png;base64,"))))
        .thenReturn(Optional.of(new OpenRouterClient.CompletionResult(
            "{\"sentiment\":\"TIEU_CUC\",\"flags\":[\"Ảnh đính kèm có dấu hiệu nhạy cảm, không phù hợp\"],\"needsAttention\":true,\"suggestedReplies\":[\"Cảm ơn bạn đã phản hồi, hình ảnh không phù hợp quy định nên shop xin phép ẩn bài.\"]}",
            "vision-model-test",
            true)));

    var ai = new AdminAiService(db, llm, staff, JsonMapper.builder().build(), media);
    var res = ai.assistReview("DG00000010");

    assertEquals(true, res.get("hasPhoto"));
    assertEquals(true, res.get("imageChecked"));
    assertEquals(true, res.get("needsAttention"));
    var flags = (List<String>) res.get("flags");
    assertTrue(flags.stream().anyMatch(f -> f.contains("nhạy cảm")));
  }
}
