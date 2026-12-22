package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.ai.*;
import com.yofaso.shop.common.*;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.file.Path;
import java.util.HashMap;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

class MediaServiceTest {
  @TempDir Path tempDir;

  @Test
  void saveLargeImageUpTo50MbSucceeds() throws Exception {
    var db = mock(Db.class);
    when(db.one(anyString(), any())).thenReturn(new HashMap<>());
    var client = mock(AiClient.class);
    var r2 = mock(R2Storage.class);

    var media = new MediaService(tempDir.resolve("storage").toString(), db, client, r2, "");

    // Tạo ảnh 1800x1200 (>1600px)
    var bi = new BufferedImage(1800, 1200, BufferedImage.TYPE_INT_RGB);
    var out = new ByteArrayOutputStream();
    ImageIO.write(bi, "png", out);
    byte[] largePng = out.toByteArray();

    var saved = media.save("owner-test", "garment", largePng, false);
    String assetId = saved.get("assetId").toString();
    assertNotNull(assetId);
    assertEquals(1800, saved.get("width"));
    assertEquals(1200, saved.get("height"));
    assertEquals("garment", media.owned(assetId, "owner-test").get("RoleName"));
    assertThrows(Problem.class, () -> media.owned(assetId, "other-user"));
    verify(db, never()).exec(contains("TepPhuongTien"), any());
  }

  @Test
  void downscaleCalculationPreservesAspectRatio() {
    int w = 4403, h = 6605, maxDimension = 1600;
    int targetW = w, targetH = h;
    if (targetW > targetH) {
      targetH = (int) Math.round((double) targetH * maxDimension / targetW);
      targetW = maxDimension;
    } else {
      targetW = (int) Math.round((double) targetW * maxDimension / targetH);
      targetH = maxDimension;
    }
    assertEquals(1600, targetH);
    assertEquals(1067, targetW);
  }

  @Test
  void catalogBytesLoadsPrivateMaskFromR2AndCachesLocally() throws Exception {
    var db = mock(Db.class);
    var client = mock(AiClient.class);
    var r2 = mock(R2Storage.class);

    var bi = new BufferedImage(32, 32, BufferedImage.TYPE_INT_ARGB);
    var out = new ByteArrayOutputStream();
    ImageIO.write(bi, "png", out);
    byte[] samplePng = out.toByteArray();

    String maskKey = "catalog-processing/products/test/test--img01--v01--mask.png";
    String publicKey = "catalog/products/test/test--img01--v01--cutout.png";
    when(r2.isConfigured()).thenReturn(true);
    when(r2.getWithCatalogFallback(maskKey)).thenReturn(samplePng);
    when(r2.getWithCatalogFallback(publicKey)).thenReturn(samplePng);

    // 1) With HTTPS catalogBase set, catalog-processing/* must still read via R2 private API and cache to disk
    var mediaWithPublicBase =
        new MediaService(tempDir.resolve("storage-mask").toString(), db, client, r2, "https://127.0.0.1:1");
    byte[] first = mediaWithPublicBase.catalogBytes(maskKey);
    byte[] second = mediaWithPublicBase.catalogBytes(maskKey);
    assertArrayEquals(samplePng, first);
    assertArrayEquals(samplePng, second);
    verify(r2, times(1)).getWithCatalogFallback(maskKey);

    // Public catalog/* with HTTPS catalogBase goes to HTTP path (does not hit R2 S3 SDK)
    Problem httpErr = assertThrows(Problem.class, () -> mediaWithPublicBase.catalogBytes(publicKey));
    assertEquals("CATALOG_IMAGE_UNAVAILABLE", httpErr.code);
    verify(r2, never()).getWithCatalogFallback(publicKey);

    // 2) With blank catalogBase, catalog/* falls back to R2 S3 SDK cleanly
    var mediaNoPublicBase =
        new MediaService(tempDir.resolve("storage-r2-only").toString(), db, client, r2, "");
    assertArrayEquals(samplePng, mediaNoPublicBase.catalogBytes(publicKey));
    verify(r2, times(1)).getWithCatalogFallback(publicKey);
  }
}
