package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.ai.*;
import com.yofaso.shop.common.*;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.file.Path;
import java.util.*;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.mockito.ArgumentCaptor;
import tools.jackson.databind.json.JsonMapper;

/** Hợp đồng đồng bộ/R2 với ảnh tổng hợp trên bảng SQL TacVuAI và Redis/EphemeralStore staging. */
class CatalogAnalysisContractTest {
  @TempDir Path temporary;

  @Test
  @SuppressWarnings("unchecked")
  void allMasksAreUploadedAndInputOrderSurvivesReversedAiResponse() throws Exception {
    var mapper = JsonMapper.builder().build();
    Map<String, Map<String, Object>> opTable = new LinkedHashMap<>();
    Db db = new Db(null, new InMemoryEphemeralStore()) {
      @Override
      public Map<String, Object> one(String sql, Object... args) {
        if (sql.contains("SELECT TenSanPham,MaDanhMuc")) {
          return Db.row("TenSanPham", "Polo", "MaDanhMuc", "DM000001");
        }
        if (sql.contains("SELECT MaDanhMucCha FROM DanhMuc")) {
          return Db.row("MaDanhMucCha", null);
        }
        return new LinkedHashMap<>();
      }

      @Override
      public long count(String sql, Object... args) {
        if (sql.contains("FROM TacVuAI WHERE MaTaiNguyen=?")) {
          String resId = String.valueOf(args[0]);
          return opTable.values().stream()
              .filter(r -> resId.equals(r.get("ResourceId"))
                  && Set.of("PENDING_SUBMIT", "QUEUED", "PROCESSING", "RECONCILING", "SYNC_FAILED").contains(r.get("StateName")))
              .count();
        }
        if (sql.contains("FROM HinhAnhSanPham WHERE MaSanPham<>")) return 0L;
        if (sql.contains("FROM TacVuAI WHERE MaTacVu=?")) {
          return opTable.containsKey(String.valueOf(args[0])) ? 1L : 0L;
        }
        return 1L;
      }

      @Override
      public String nextId(String prefix) {
        return prefix + "00000001";
      }

      @Override
      public List<Map<String, Object>> rows(String sql, Object... args) {
        if (sql.contains("FROM TacVuAI WHERE MaTacVu=?")) {
          var r = opTable.get(String.valueOf(args[0]));
          return r == null ? List.of() : List.of(new LinkedHashMap<>(r));
        }
        if (sql.contains("FROM TacVuAI WHERE TrangThai IN")) {
          return opTable.values().stream()
              .filter(r -> Set.of("PENDING_SUBMIT", "QUEUED", "PROCESSING", "RECONCILING").contains(r.get("StateName")))
              .map(r -> (Map<String, Object>) new LinkedHashMap<>(r))
              .toList();
        }
        return List.of();
      }

      @Override
      public int exec(String sql, Object... args) {
        if (sql.startsWith("INSERT INTO TacVuAI")) {
          String id = String.valueOf(args[0]);
          opTable.put(id, Db.row("OperationId", id, "OwnerId", args[1], "KindName", args[2], "ResourceId", args[3],
              "Payload", args[4], "StateName", "PENDING_SUBMIT", "Simulated", true, "Revision", 1, "Attempts", 0));
        } else if (sql.startsWith("UPDATE TacVuAI SET MaJobAI=?")) {
          var r = opTable.get(String.valueOf(args[1]));
          if (r != null) r.put("JobId", args[0]);
        } else if (sql.startsWith("UPDATE TacVuAI SET TrangThai=?,MoPhong=?,KetQua=?")) {
          var r = opTable.get(String.valueOf(args[6]));
          if (r != null) {
            r.put("StateName", args[0]);
            r.put("Simulated", args[1]);
            r.put("ResultJson", args[2]);
            r.put("LastError", args[3]);
            r.put("Retryable", args[4]);
            r.put("Attempts", 0);
          }
        }
        return 1;
      }
    };

    var client = mock(AiClient.class);
    var r2 = mock(R2Storage.class);
    when(r2.createCatalogObject(anyString(), any())).thenReturn(true);
    var media = new MediaService(temporary.resolve("images").toString(), db, client, r2, "");
    var output = new ByteArrayOutputStream();
    ImageIO.write(new BufferedImage(128, 192, BufferedImage.TYPE_INT_RGB), "png", output);
    byte[] png = output.toByteArray();
    when(client.upload(any(), eq("garment"))).thenAnswer(i -> Map.of("assetId", UUID.randomUUID().toString().replace("-", "")));
    when(client.download(anyString())).thenReturn(png);
    String first = media.save("owner", "garment", png, false).get("assetId").toString();
    String second = media.save("owner", "garment", png, false).get("assetId").toString();
    var keys = new Idempotency(db, mapper);
    var service = new AiService(db, client, media, mapper, keys, false);
    var operation = service.analyze("owner", "analysis-mask-key", "SPTEST", new AiController.Analysis(List.of(first, second), List.of()));
    String id = operation.get("operationId").toString();
    assertTrue(id.startsWith("PA"), "Mã tác vụ phân tích phải dùng prefix PA: " + id);

    when(client.post(eq("/internal/v1/products/analyze"), any())).thenAnswer(i -> {
      var request = (Map<String, Object>) i.getArgument(1);
      var sources = (List<String>) request.get("productAssetIds");
      var variants = new ArrayList<Map<String, Object>>();
      for (int n = 1; n >= 0; n--) {
        variants.add(Db.row("sourceAssetId", sources.get(n), "category", "short_sleeved_shirt",
            "cutout", Map.of("assetId", "cutout" + n), "mask", Map.of("assetId", "mask" + n)));
      }
      return Map.of("jobId", "testJob", "status", "COMPLETED", "simulated", false,
          "result", Map.of("vtonCategory", "upper_body", "variants", variants));
    });

    service.processDue();
    var completed = service.operation(id, "owner");
    assertEquals("COMPLETED", completed.get("status"), completed.toString());
    var result = (Map<String, Object>) completed.get("result");
    var variants = (List<Map<String, Object>>) result.get("variants");
    assertEquals(first, variants.getFirst().get("sourceAssetId"));
    assertTrue(variants.getFirst().get("maskKey").toString().endsWith("--img01--v01--mask.png"));

    var capture = ArgumentCaptor.forClass(String.class);
    verify(r2, times(6)).createCatalogObject(capture.capture(), any());
    var uploaded = capture.getAllValues();
    assertEquals(6, new HashSet<>(uploaded).size());
    assertEquals(2, uploaded.stream().filter(k -> k.endsWith("--mask.png")).count());
    String storageCode = "m-Polo";
    assertTrue(uploaded.stream().allMatch(k -> k.contains("/products/" + storageCode + "/" + storageCode + "--")));
    assertTrue(uploaded.stream().anyMatch(k -> k.startsWith("catalog-processing/products/" + storageCode + "/")));
    assertTrue(uploaded.stream().anyMatch(k -> k.startsWith("catalog/products/" + storageCode + "/")));
    assertEquals(first, media.owned(first, "owner").get("AssetId"));
    assertEquals("COMPLETED", opTable.get(id).get("StateName"));
  }
}
