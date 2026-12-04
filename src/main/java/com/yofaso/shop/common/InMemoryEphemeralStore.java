package com.yofaso.shop.common;

import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Fallback trong bộ nhớ RAM có kiểm tra hạn TTL (dùng cho unit test và dev local khi chưa bật Redis).
 * Không ghi file xuống đĩa và không tạo khóa backend.lock.
 */
public class InMemoryEphemeralStore implements EphemeralStore {
  private record Entry(Map<String, Object> value, long expiresAtMs) {}

  private final ConcurrentHashMap<String, Entry> store = new ConcurrentHashMap<>();
  private final ConcurrentHashMap<String, Set<String>> userTokenIndex = new ConcurrentHashMap<>();
  private final ConcurrentHashMap<String, String> emailResetIndex = new ConcurrentHashMap<>();

  private static String composite(String namespace, String key) {
    return namespace + ":" + key;
  }

  private static long deadline(Duration ttl) {
    if (ttl == null || ttl.isZero() || ttl.isNegative()) return Long.MAX_VALUE;
    return System.currentTimeMillis() + ttl.toMillis();
  }

  private static boolean expired(Entry e) {
    return e == null || e.expiresAtMs() <= System.currentTimeMillis();
  }

  @Override
  public void put(String namespace, String key, Map<String, Object> value, Duration ttl) {
    if (namespace == null || key == null || value == null) return;
    store.put(composite(namespace, key), new Entry(new LinkedHashMap<>(value), deadline(ttl)));
  }

  @Override
  public Map<String, Object> get(String namespace, String key) {
    if (namespace == null || key == null) return null;
    String k = composite(namespace, key);
    Entry e = store.get(k);
    if (expired(e)) {
      if (e != null) store.remove(k, e);
      return null;
    }
    return new LinkedHashMap<>(e.value());
  }

  @Override
  public Map<String, Object> consume(String namespace, String key) {
    if (namespace == null || key == null) return null;
    Entry e = store.remove(composite(namespace, key));
    if (expired(e)) return null;
    return new LinkedHashMap<>(e.value());
  }

  @Override
  public synchronized void patch(String namespace, String key, Duration ttl, Object... fields) {
    if (namespace == null || key == null) return;
    String k = composite(namespace, key);
    Entry e = store.get(k);
    if (expired(e)) {
      if (e != null) store.remove(k, e);
      return;
    }
    var updated = new LinkedHashMap<>(e.value());
    for (int i = 0; i + 1 < fields.length; i += 2) {
      updated.put(fields[i].toString(), fields[i + 1]);
    }
    long nextDeadline = ttl != null ? deadline(ttl) : e.expiresAtMs();
    store.put(k, new Entry(updated, nextDeadline));
  }

  @Override
  public void remove(String namespace, String key) {
    if (namespace == null || key == null) return;
    store.remove(composite(namespace, key));
  }

  @Override
  public void putUserToken(String userId, String tokenHash, Map<String, Object> value, Duration ttl) {
    put("refresh", tokenHash, value, ttl);
    if (userId != null && !userId.isBlank()) {
      userTokenIndex.computeIfAbsent(userId, k -> ConcurrentHashMap.newKeySet()).add(tokenHash);
    }
  }

  @Override
  public void revokeUserTokens(String userId) {
    if (userId == null || userId.isBlank()) return;
    Set<String> hashes = userTokenIndex.remove(userId);
    if (hashes != null) {
      for (String h : hashes) {
        remove("refresh", h);
      }
    }
    // Phòng trường hợp test/caller ghi trực tiếp namespace "refresh" mà không qua putUserToken
    store.entrySet().removeIf(e ->
        e.getKey().startsWith("refresh:") && userId.equals(e.getValue().value().get("MaNguoiDung")));
  }

  @Override
  public synchronized void putResetToken(
      String emailHash, String requestId, Map<String, Object> value, Duration ttl) {
    String prevId = emailResetIndex.put(emailHash, requestId);
    if (prevId != null && !prevId.equals(requestId)) {
      remove("passwordreset", prevId);
    }
    put("passwordreset", requestId, value, ttl);
  }
}
