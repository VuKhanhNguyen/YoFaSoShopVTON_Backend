package com.yofaso.shop.ai;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.InMemoryEphemeralStore;
import com.yofaso.shop.common.Problem;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.file.Path;
import java.util.*;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

class MediaServiceQuotaTest {

  private static byte[] samplePng() throws Exception {
    var img = new BufferedImage(128, 128, BufferedImage.TYPE_INT_RGB);
    var out = new ByteArrayOutputStream();
    ImageIO.write(img, "png", out);
    return out.toByteArray();
  }

  private static class InMemoryMediaDb extends Db {
    InMemoryMediaDb() {
      super(null, new InMemoryEphemeralStore());
    }

    @Override
    public Map<String, Object> one(String sql, Object... args) {
      return Map.of("MaNguoiDung", args[0]);
    }
  }

  @Test
  void shopPersonReusesCachedAssetAndQuotaExcludesShopModelsAndR2Snapshots(@TempDir Path temp) throws Exception {
    var db = new InMemoryMediaDb();
    var media = new MediaService(temp.resolve("storage").toString(), db, null, null, "");
    for (int i = 0; i < 110; i++) {
      String r2Key = "tryon/TD" + i + "/p--person.png";
      media.registerR2Asset("ND00000027", r2Key, "person", "x.png");
    }

    String first = media.shopPerson("ND00000027", "female");
    String second = media.shopPerson("ND00000027", "female");
    assertEquals(first, second, "shopPerson phải tái sử dụng ảnh mẫu đã lưu thay vì tạo bản trùng");

    var uploaded = media.save("ND00000027", "person", samplePng(), false);
    String uploadedId = uploaded.get("assetId").toString();
    assertNotNull(uploadedId, "Ảnh R2 snapshot và ảnh mẫu shop không được chiếm quota 100 ảnh upload");

    // Xóa cache EphemeralStore (giả lập Redis flush): vẫn khôi phục owner/role từ tên file trên đĩa và chặn IDOR
    db.ephemeral().remove("media", uploadedId);
    assertEquals("person", media.owned(uploadedId, "ND00000027").get("RoleName"));
    assertThrows(Problem.class, () -> media.owned(uploadedId, "ND00000099"));

    // Admin / catalog uploads (garment, reference, hoặc enforceQuota=false) không bị giới hạn 100 ảnh
    assertNotNull(media.save("ND00000001", "garment", samplePng(), false).get("assetId"));
    assertNotNull(media.save("ND00000001", "reference", samplePng(), false).get("assetId"));
    assertNotNull(media.save("ND00000001", "person", samplePng(), false, false).get("assetId"));
  }

  @Test
  void remoteReuploadsWhenCachedAiAssetReturns404(@TempDir Path temp) throws Exception {
    var db = new InMemoryMediaDb();
    var ai = mock(AiClient.class);
    var media = new MediaService(temp.resolve("storage").toString(), db, ai, null, "");

    String localId = media.save("ND00000027", "person", samplePng(), false).get("assetId").toString();
    String staleRemote = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
    String freshRemote = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb";
    media.updateAiAssetId(localId, staleRemote);

    when(ai.getVton("/internal/v1/assets/" + staleRemote))
        .thenThrow(new Problem(404, "AI_HTTP_404", "Chưa tìm thấy tài nguyên AI."));
    when(ai.upload(any(), eq("person"))).thenReturn(Map.of("assetId", freshRemote));

    assertEquals(freshRemote, media.remote(localId));
    assertEquals(freshRemote, media.findMediaById(localId).get("AiAssetId"));
    verify(ai, times(1)).upload(any(), eq("person"));
  }
}
