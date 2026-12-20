package com.yofaso.shop.ai;

import static org.junit.jupiter.api.Assertions.*;

import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Idempotency;
import com.yofaso.shop.common.InMemoryEphemeralStore;
import com.yofaso.shop.common.Problem;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.file.Path;
import java.util.*;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import tools.jackson.databind.json.JsonMapper;

class AiServiceWorkflowTest {

  private static byte[] samplePng() throws Exception {
    var img = new BufferedImage(128, 128, BufferedImage.TYPE_INT_RGB);
    var out = new ByteArrayOutputStream();
    ImageIO.write(img, "png", out);
    return out.toByteArray();
  }

  private static class FakeAiDb extends Db {
    final Map<String, Map<String, Object>> opTable = new LinkedHashMap<>();
    final List<String> executedSql = new ArrayList<>();
    final List<String> queriedSql = new ArrayList<>();
    Map<String, Object> sessionOne = new LinkedHashMap<>();
    Map<String, Object> variantOne = new LinkedHashMap<>();
    Map<String, Object> cutoutOne = new LinkedHashMap<>();
    List<Map<String, Object>> refRows = new ArrayList<>();
    Map<String, Map<String, Object>> linkedSessions = new LinkedHashMap<>();
    List<Map<String, Object>> historyRows = new ArrayList<>();
    long countResult = 0L;

    FakeAiDb() {
      super(null, new InMemoryEphemeralStore());
    }

    @Override
    public Map<String, Object> one(String sql, Object... args) {
      if (sql.contains("FROM NguoiDung")) return Map.of("MaNguoiDung", args[0]);
      if (sql.contains("FROM BienTheSanPham") && !variantOne.isEmpty()) return new LinkedHashMap<>(variantOne);
      if (sql.contains("DuongDanAnhBocNen") && !cutoutOne.isEmpty()) return new LinkedHashMap<>(cutoutOne);
      return new LinkedHashMap<>(sessionOne);
    }

    @Override
    public List<Map<String, Object>> rows(String sql, Object... args) {
      queriedSql.add(sql);
      if (sql.contains("FROM DanhMuc") && args.length > 0 && "DM000004".equals(args[0])) {
        return List.of(Map.of("MaDanhMucCha", "DM000002"));
      }
      if (sql.contains("FROM HinhAnhSanPham")
          && !sql.contains("FROM PhienThuDoAo")
          && sql.contains("LIKE '%--ref%'")) {
        return new ArrayList<>(refRows);
      }
      if (sql.contains("FROM TacVuAI WHERE MaTacVu=?")) {
        var r = opTable.get(String.valueOf(args[0]));
        return r == null ? List.of() : List.of(new LinkedHashMap<>(r));
      }
      if (sql.contains("WHERE TrangThai IN ('PENDING_SUBMIT'")) {
        return opTable.values().stream()
            .filter(r -> "PENDING_SUBMIT".equals(r.get("StateName")))
            .map(LinkedHashMap::new)
            .collect(java.util.stream.Collectors.toList());
      }
      if (sql.contains("FROM PhienThuDoAo") && sql.contains("ORDER BY t.ThoiGianKhoiTao")) {
        return historyRows.stream().map(LinkedHashMap::new).collect(java.util.stream.Collectors.toList());
      }
      if (sql.contains("FROM PhienThuDoAo") && args.length >= 2) {
        var linked = linkedSessions.get(String.valueOf(args[1]));
        return linked == null ? List.of() : List.of(new LinkedHashMap<>(linked));
      }
      return List.of();
    }

    @Override
    public long count(String sql, Object... args) {
      queriedSql.add(sql);
      if (sql.contains("FROM PhienThuDoAo WHERE MaPhienThuDo=?")) return 1L;
      if (sql.contains("FROM PhienThuDoAo t WHERE t.MaNguoiDung=?")) return countResult;
      return 0L;
    }

    @Override
    public int exec(String sql, Object... args) {
      executedSql.add(sql);
      if (sql.startsWith("INSERT INTO TacVuAI")) {
        opTable.put(
            String.valueOf(args[0]),
            Db.row(
                "OperationId", args[0],
                "OwnerId", args[1],
                "KindName", args[2],
                "ResourceId", args[3],
                "Payload", args[4],
                "StateName", "PENDING_SUBMIT",
                "JobId", null,
                "Revision", 1,
                "Attempts", 0,
                "Simulated", true,
                "Retryable", false));
      }
      if (sql.startsWith("UPDATE TacVuAI SET DuLieuDauVao=?,LanThuLaiAnh=?")) {
        var r = opTable.get(String.valueOf(args[2]));
        if (r != null) {
          r.put("Payload", args[0]);
          r.put("Revision", args[1]);
          r.put("JobId", null);
          r.put("StateName", "PENDING_SUBMIT");
          r.put("LastError", null);
          r.put("Retryable", false);
          r.put("ResultJson", null);
          r.put("Attempts", 0);
        }
      }
      if (sql.startsWith("UPDATE TacVuAI SET TrangThai=?")) {
        var r = opTable.get(String.valueOf(args[6]));
        if (r != null) {
          r.put("StateName", args[0]);
        }
      }
      return 1;
    }
  }

  @Test
  void replacePersonReusesSameSessionWithRevisionedAiSessionId(@TempDir Path temp) throws Exception {
    var mapper = JsonMapper.builder().build();
    var db = new FakeAiDb();
    db.sessionOne.putAll(
        Db.row(
            "sessionId", "TD00000105",
            "variantId", "BT00000001",
            "productId", "SP00000001",
            "categoryId", "DM000004",
            "productName", "Áo sơ mi",
            "vtonCategory", "upper_body",
            "status", "CHO_XU_LY",
            "personAssetId", "newperson",
            "sourceSessionId", null));

    var media = new MediaService(temp.resolve("storage").toString(), db, null, null, "");
    String newPerson = media.save("ND00000027", "person", samplePng(), false).get("assetId").toString();

    db.opTable.put(
        "TD00000105",
        Db.row(
            "OperationId", "TD00000105",
            "OwnerId", "ND00000027",
            "KindName", "TRY_ON",
            "ResourceId", "TD00000105",
            "Payload", mapper.writeValueAsString(Map.of("sessionId", "TD00000105", "personAssetId", "oldperson")),
            "StateName", "FAILED",
            "JobId", "job-old",
            "Revision", 1,
            "Attempts", 1,
            "LastError", "PERSON_VALIDATION_FAILED"));

    var aiService = new AiService(db, null, media, mapper, new Idempotency(db, mapper), false);
    var updated =
        aiService.replacePerson(
            "TD00000105", "ND00000027", new AiController.ReplacePerson(newPerson, null, true));

    assertEquals("TD00000105", updated.get("sessionId"));
    assertEquals("PENDING_SUBMIT", updated.get("status"));
    assertEquals("NU", updated.get("productGender"));
    assertEquals("QUEUED", updated.get("stage"));
    var op = db.opTable.get("TD00000105");
    assertEquals(2, ((Number) op.get("Revision")).intValue());
    assertNull(op.get("JobId"));
    @SuppressWarnings("unchecked")
    Map<String, Object> payload = mapper.readValue(op.get("Payload").toString(), Map.class);
    assertEquals("TD00000105-r2", payload.get("sessionId"));
    assertEquals(newPerson, payload.get("personAssetId"));
    assertTrue(db.executedSql.stream().anyMatch(s -> s.contains("UPDATE PhienThuDoAo")));

    // Không cho đổi ảnh khi phiên đang chờ xử lý
    Problem err =
        assertThrows(
            Problem.class,
            () ->
                aiService.replacePerson(
                    "TD00000105", "ND00000027", new AiController.ReplacePerson(newPerson, null, true)));
    assertEquals(409, err.status);
    assertEquals("SESSION_NOT_REPLACEABLE", err.code);
  }

  @Test
  void promoteResultCreatesPersonAssetAndBlocksDress(@TempDir Path temp) throws Exception {
    var mapper = JsonMapper.builder().build();
    var db = new FakeAiDb();
    var media = new MediaService(temp.resolve("storage").toString(), db, null, null, "");
    String resultAsset = media.save("ND00000027", "result", samplePng(), false, false).get("assetId").toString();
    var aiService = new AiService(db, null, media, mapper, new Idempotency(db, mapper), false);

    // Chặn Đầm liền (dress)
    db.sessionOne.putAll(
        Map.of(
            "sessionId", "TD00000200",
            "status", "THANH_CONG",
            "resultAssetId", resultAsset,
            "personFrame", "FULL_BODY",
            "vtonCategory", "dress",
            "categoryId", "DM000007"));
    Problem dressErr =
        assertThrows(Problem.class, () -> aiService.promoteResultToPerson("TD00000200", "ND00000027"));
    assertEquals(422, dressErr.status);
    assertEquals("CHAIN_DRESS_FORBIDDEN", dressErr.code);

    // Cho phép upper_body và tạo asset role=person mới
    db.sessionOne.put("vtonCategory", "upper_body");
    db.sessionOne.put("categoryId", "DM000004");
    var promoted = aiService.promoteResultToPerson("TD00000200", "ND00000027");
    String promotedId = promoted.get("personAssetId").toString();
    assertNotEquals(resultAsset, promotedId);
    assertEquals("person", media.owned(promotedId, "ND00000027").get("RoleName"));
    assertEquals("upper_body", promoted.get("sourceCategory"));
    assertEquals("FULL_BODY", promoted.get("personFrame"));
    assertEquals("NU", promoted.get("productGender"));
    assertEquals("TD00000200", media.sourceSessionId(promotedId));
  }

  @Test
  void chainedSessionExposesPairedItemFromPreviousSession(@TempDir Path temp) throws Exception {
    var mapper = JsonMapper.builder().build();
    var db = new FakeAiDb();
    db.sessionOne.putAll(
        Db.row(
            "sessionId", "TD00000302",
            "variantId", "BT00000020",
            "productId", "SP00000010",
            "categoryId", "DM000006",
            "productName", "Quần Tây Ống Đứng",
            "vtonCategory", "lower_body",
            "sku", "SKU-QT-10",
            "size", "M",
            "colorName", "Đen",
            "colorHex", "#111827",
            "status", "THANH_CONG",
            "personAssetId", "promoted-person",
            "sourceSessionId", "TD00000301"));
    db.linkedSessions.put(
        "TD00000301",
        Map.of(
            "sessionId", "TD00000301",
            "variantId", "BT00000001",
            "productId", "SP00000001",
            "productName", "Áo Sơ Mi Lụa",
            "vtonCategory", "upper_body",
            "sku", "SKU-SM-01",
            "size", "S",
            "colorName", "Trắng Ngà",
            "colorHex", "#FAF6F0",
            "productImageUrl", "/api/v1/catalog/images/HA01/content?kind=original"));
    db.opTable.put(
        "TD00000302",
        Db.row(
            "OperationId", "TD00000302",
            "OwnerId", "ND00000027",
            "KindName", "TRY_ON",
            "ResourceId", "TD00000302",
            "StateName", "COMPLETED",
            "Simulated", false));

    var media = new MediaService(temp.resolve("storage").toString(), db, null, null, "");
    var aiService = new AiService(db, null, media, mapper, new Idempotency(db, mapper), false);
    var sessionB = aiService.session("TD00000302", "ND00000027");
    assertEquals("TD00000301", sessionB.get("sourceSessionId"));
    @SuppressWarnings("unchecked")
    Map<String, Object> paired = (Map<String, Object>) sessionB.get("pairedItem");
    assertNotNull(paired);
    assertEquals("SP00000001", paired.get("productId"));
    assertEquals("SKU-SM-01", paired.get("sku"));
    assertEquals("S", paired.get("size"));
  }

  @Test
  void processDueUploadsColorMatchedReferenceAndDegradesGracefullyWhenMissing(@TempDir Path temp) throws Exception {
    var mapper = JsonMapper.builder().build();
    var db = new FakeAiDb();
    db.variantOne.putAll(
        Db.row(
            "MaSanPham", "SP00000010",
            "TenSanPham", "Áo kiểu ren peplum trắng",
            "ChatLieu", "Ren cotton",
            "PhanLoaiVTON", "upper_body",
            "TieuLoaiTrangPhuc", "short_sleeved_shirt",
            "ChieuDaiTrangPhuc", "AO_TIEU_CHUAN",
            "KieuDang", "OM_SAT",
            "LoaiCapQuan", "KHONG_AP_DUNG",
            "LoaiHoaTiet", "VAI_TRON",
            "KichCo", "S",
            "TenMau", "Trắng kem",
            "MaMauSac", "#F5F2EB"));

    List<String> uploadedRoles = new ArrayList<>();
    List<Map<String, Object>> submittedPayloads = new ArrayList<>();
    var stubAi =
        new AiClient("http://127.0.0.1:8000", "12345678901234567890123456789012", 2, 2, 2) {
          @Override
          Map<String, Object> getVton(String path) {
            throw new Problem(404, "AI_HTTP_404", "not found");
          }

          @Override
          public Map<String, Object> upload(byte[] bytes, String role) {
            uploadedRoles.add(role);
            return Map.of("assetId", "ai_" + role + "_" + uploadedRoles.size());
          }

          @Override
          @SuppressWarnings("unchecked")
          Map<String, Object> postVton(String path, Object body) {
            submittedPayloads.add(new LinkedHashMap<>((Map<String, Object>) body));
            return Map.of("jobId", "job_vton_" + submittedPayloads.size(), "status", "QUEUED", "simulated", false);
          }
        };

    var media = new MediaService(temp.resolve("storage").toString(), db, stubAi, null, "");
    String personId = media.save("ND00000027", "person", samplePng(), false).get("assetId").toString();
    String garmentId = media.save("ND00000027", "garment", samplePng(), false).get("assetId").toString();
    String refId = media.save("ND00000027", "reference", samplePng(), false).get("assetId").toString();

    db.cutoutOne.put("DuongDanAnhBocNen", garmentId);
    db.refRows.add(Map.of("DuongDanAnhGoc", refId));

    var aiService = new AiService(db, stubAi, media, mapper, new Idempotency(db, mapper), false);
    aiService.create("ND00000027", "idem-ref-ok", new AiController.TryOn("BT00000010", personId, 42, 20, 1, true));
    aiService.processDue();

    assertEquals(1, submittedPayloads.size());
    var sent = submittedPayloads.getFirst();
    assertFalse(sent.containsKey("referenceKey"));
    assertTrue(String.valueOf(sent.get("referenceAssetId")).startsWith("ai_reference_"));
    assertTrue(uploadedRoles.contains("reference"));
    assertEquals("KHONG_AP_DUNG", sent.get("catalogWaist"));
    assertTrue(
        db.queriedSql.stream()
            .anyMatch(
                s ->
                    s.contains("LIKE '%--ref%'")
                        && s.contains("ORDER BY (h.MaMauSac = b.MaMauSac) DESC")
                        && !s.contains("AND h.MaMauSac=b.MaMauSac")),
        "SQL chọn --ref phải ưu tiên khớp màu và fallback sang --ref cùng sản phẩm khi lệch hex màu");

    // Nếu ảnh --ref bị lỗi/thiếu trên storage, lượt thử đồ chính vẫn gửi đi thành công không crash
    db.refRows.clear();
    db.refRows.add(Map.of("DuongDanAnhGoc", "catalog/products/missing/missing--ref01--v01--original.png"));
    aiService.create("ND00000027", "idem-ref-missing", new AiController.TryOn("BT00000010", personId, 42, 20, 1, true));
    aiService.processDue();

    assertEquals(2, submittedPayloads.size());
    var sentFallback = submittedPayloads.get(1);
    assertFalse(sentFallback.containsKey("referenceKey"));
    assertFalse(sentFallback.containsKey("referenceAssetId"));
  }

  @Test
  @SuppressWarnings("unchecked")
  void historyPageReturnsTotalPagesAndFiltersByStatus(@TempDir Path temp) throws Exception {
    var mapper = JsonMapper.builder().build();
    var db = new FakeAiDb();
    db.countResult = 16L;
    for (int i = 1; i <= 8; i++) {
      db.historyRows.add(
          Db.row(
              "sessionId", "PT0000000" + i,
              "variantId", "BT00000001",
              "productId", "SP00000001",
              "categoryId", "DM000001",
              "productName", "Áo sơ mi " + i,
              "vtonCategory", "upper_body",
              "status", "THANH_CONG"));
    }

    var stubAi = new AiClient("http://127.0.0.1:8000", "12345678901234567890123456789012", 2, 2, 2);
    var media = new MediaService(temp.resolve("storage").toString(), db, stubAi, null, "");
    var aiService = new AiService(db, stubAi, media, mapper, new Idempotency(db, mapper), false);

    // Exact multiple (16 / 8 = 2 pages, never 3)
    var pagedAll = aiService.historyPage("ND00000001", 0, 8, null);
    assertEquals(0, pagedAll.get("page"));
    assertEquals(8, pagedAll.get("size"));
    assertEquals(16L, pagedAll.get("total"));
    assertEquals(2, pagedAll.get("totalPages"));
    assertEquals(8, ((List<?>) pagedAll.get("items")).size());

    // COMPLETED status filter hits both COUNT(*) and SELECT
    db.queriedSql.clear();
    aiService.historyPage("ND00000001", 0, 8, "COMPLETED");
    long completedCountSql = db.queriedSql.stream()
        .filter(s -> s.contains("SELECT COUNT(*)") && s.contains("t.TrangThaiPhien='THANH_CONG'"))
        .count();
    long completedSelectSql = db.queriedSql.stream()
        .filter(s -> s.contains("ORDER BY t.ThoiGianKhoiTao") && s.contains("t.TrangThaiPhien='THANH_CONG'"))
        .count();
    assertEquals(1, completedCountSql);
    assertEquals(1, completedSelectSql);

    // PENDING status filter maps to CHO_XU_LY + DANG_RENDER_GPU
    db.queriedSql.clear();
    aiService.historyPage("ND00000001", 0, 8, "PENDING");
    assertTrue(
        db.queriedSql.stream()
            .anyMatch(s -> s.contains("t.TrangThaiPhien IN ('CHO_XU_LY','DANG_RENDER_GPU')")));

    // Invalid status returns 400 STATUS_INVALID
    Problem err = assertThrows(Problem.class, () -> aiService.historyPage("ND00000001", 0, 8, "BOGUS"));
    assertEquals(400, err.status);
    assertEquals("STATUS_INVALID", err.code);

    // Legacy history(owner, page, size) remains backward-compatible List
    var legacy = aiService.history("ND00000001", 0, 20);
    assertEquals(8, legacy.size());
  }
}
