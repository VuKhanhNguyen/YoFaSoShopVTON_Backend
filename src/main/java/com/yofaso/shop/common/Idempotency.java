package com.yofaso.shop.common;

import java.security.MessageDigest;
import java.time.Duration;
import java.util.HexFormat;
import java.util.Map;
import java.util.Set;
import org.springframework.stereotype.Service;
import tools.jackson.databind.json.JsonMapper;

/** Fingerprint trên Redis/EphemeralStore (TTL 24h); đối chiếu SQL khi retry. */
@Service
public class Idempotency {
  private static final Duration IDEMPOTENCY_TTL = Duration.ofHours(24);
  private final Db db;
  private final JsonMapper json;

  /** Nhận DB và JSON mapper cho fingerprint payload. */
  public Idempotency(Db db, JsonMapper json) {
    this.db = db;
    this.json = json;
  }

  /** SHA256 dùng cho refresh token và fingerprint; không lưu token thô. */
  public static String hash(String value) {
    try {
      return HexFormat.of()
          .formatHex(
              MessageDigest.getInstance("SHA-256")
                  .digest(value.getBytes(java.nio.charset.StandardCharsets.UTF_8)));
    } catch (Exception e) {
      throw new IllegalStateException(e);
    }
  }

  /** Khóa user trước để hai request cùng người không cùng tạo một tài nguyên. */
  public String existing(String owner, String scope, String key, Object payload) {
    Problem.require(
        key != null && key.matches("[A-Za-z0-9_-]{8,80}"),
        400,
        "IDEMPOTENCY_KEY_INVALID",
        "Idempotency-Key cần 8..80 chữ/số/-/_.");
    db.one("SELECT MaNguoiDung FROM NguoiDung WHERE MaNguoiDung=? FOR UPDATE", owner);
    String fingerprint = hash(json.writeValueAsString(payload));
    String identity = hash(owner + ":" + scope + ":" + key);
    var r = db.ephemeral().get("idempotency", identity);
    if (r != null) {
      Problem.require(
          fingerprint.equals(r.get("Fingerprint")),
          409,
          "IDEMPOTENCY_CONFLICT",
          "Key đã dùng với nội dung khác.");
      String id = Db.text(r, "ResourceId");
      if (id.isEmpty()) return null;
      if (scope.equals("ORDER") || scope.equals("POS_ORDER")) {
        return db.count("SELECT COUNT(*) FROM DonHang WHERE MaDonHang=?", id) > 0 ? id : null;
      }
      if (scope.equals("PRODUCT_CREATE")) {
        return db.count("SELECT COUNT(*) FROM SanPham WHERE MaSanPham=?", id) > 0 ? id : null;
      }
      if (scope.equals("VARIANT_CREATE")) {
        return db.count("SELECT COUNT(*) FROM BienTheSanPham WHERE MaBienThe=?", id) > 0 ? id : null;
      }
      if (scope.equals("INVENTORY_ADJUST")) {
        return db.count("SELECT COUNT(*) FROM BienDongKho WHERE MaBienDong=?", id) > 0 ? id : null;
      }
      if (scope.equals("TRY_ON") && db.count("SELECT COUNT(*) FROM PhienThuDoAo WHERE MaPhienThuDo=?", id) == 0) {
        return null;
      }
      if (Set.of("TRY_ON", "ANALYSIS").contains(scope)
          && db.count("SELECT COUNT(*) FROM TacVuAI WHERE MaTacVu=?", id) == 0) {
        return null;
      }
      return id;
    }
    db.ephemeral().put("idempotency", identity, Map.of("identity", identity, "Fingerprint", fingerprint), IDEMPOTENCY_TTL);
    if (org.springframework.transaction.support.TransactionSynchronizationManager.isSynchronizationActive()) {
      org.springframework.transaction.support.TransactionSynchronizationManager.registerSynchronization(
          new org.springframework.transaction.support.TransactionSynchronization() {
            @Override
            public void afterCompletion(int status) {
              if (status == STATUS_ROLLED_BACK) db.ephemeral().remove("idempotency", identity);
            }
          });
    }
    return null;
  }

  /** Gắn ID tài nguyên vào bản ghi idempotency trên Redis/EphemeralStore. */
  public void complete(String owner, String scope, String key, String id) {
    db.ephemeral().patch("idempotency", hash(owner + ":" + scope + ":" + key), IDEMPOTENCY_TTL, "ResourceId", id);
  }

  /**
   * Cấp ID tuần tự ổn định cho idempotency key.
   * Nếu key này đã sinh ID trong lần gọi trước, trả lại chính ID đó để tránh bỏ phí số thứ tự.
   */
  public String resourceId(String owner, String scope, String key, String prefix) {
    String identity = hash(owner + ":" + scope + ":" + key);
    var r = db.ephemeral().get("idempotency", identity);
    if (r != null) {
      String resId = Db.text(r, "ResourceId");
      if (!resId.isEmpty()) {
        return resId;
      }
    }
    String next = db.nextId(prefix);
    db.ephemeral().patch("idempotency", identity, IDEMPOTENCY_TTL, "ResourceId", next);
    return next;
  }
}
