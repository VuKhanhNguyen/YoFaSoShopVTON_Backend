package com.yofaso.shop.common;

import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import org.springframework.data.redis.core.StringRedisTemplate;
import tools.jackson.databind.json.JsonMapper;

/**
 * Kho lưu trữ trạng thái tạm trên Redis (dùng cho Docker & Production đa replica với native TTL).
 */
public class RedisEphemeralStore implements EphemeralStore {
  private final StringRedisTemplate redis;
  private final JsonMapper json;
  private final String prefix;

  public RedisEphemeralStore(StringRedisTemplate redis, JsonMapper json, String prefix) {
    this.redis = redis;
    this.json = json;
    this.prefix = (prefix == null || prefix.isBlank()) ? "yofaso:" : prefix;
  }

  private String key(String namespace, String id) {
    return prefix + namespace + ":" + id;
  }

  @SuppressWarnings("unchecked")
  private Map<String, Object> decode(String raw) {
    if (raw == null || raw.isBlank()) return null;
    try {
      return new LinkedHashMap<>(json.readValue(raw, Map.class));
    } catch (Exception e) {
      return null;
    }
  }

  private String encode(Map<String, Object> value) {
    try {
      return json.writeValueAsString(value);
    } catch (Exception e) {
      throw new Problem(503, "EPHEMERAL_UNAVAILABLE", "Không ghi được trạng thái tạm Redis.");
    }
  }

  @Override
  public void put(String namespace, String key, Map<String, Object> value, Duration ttl) {
    if (namespace == null || key == null || value == null) return;
    String k = key(namespace, key);
    String serialized = encode(value);
    if (ttl != null && !ttl.isZero() && !ttl.isNegative()) {
      redis.opsForValue().set(k, serialized, ttl);
    } else {
      redis.opsForValue().set(k, serialized);
    }
  }

  @Override
  public Map<String, Object> get(String namespace, String key) {
    if (namespace == null || key == null) return null;
    return decode(redis.opsForValue().get(key(namespace, key)));
  }

  @Override
  public Map<String, Object> consume(String namespace, String key) {
    if (namespace == null || key == null) return null;
    return decode(redis.opsForValue().getAndDelete(key(namespace, key)));
  }

  @Override
  public void patch(String namespace, String key, Duration ttl, Object... fields) {
    if (namespace == null || key == null) return;
    String k = key(namespace, key);
    Map<String, Object> current = decode(redis.opsForValue().get(k));
    if (current == null) return;
    for (int i = 0; i + 1 < fields.length; i += 2) {
      current.put(fields[i].toString(), fields[i + 1]);
    }
    Duration effectiveTtl = ttl;
    if (effectiveTtl == null) {
      Long remainingSec = redis.getExpire(k);
      if (remainingSec != null && remainingSec > 0) {
        effectiveTtl = Duration.ofSeconds(remainingSec);
      }
    }
    put(namespace, key, current, effectiveTtl);
  }

  @Override
  public void remove(String namespace, String key) {
    if (namespace == null || key == null) return;
    redis.delete(key(namespace, key));
  }

  @Override
  public void putUserToken(String userId, String tokenHash, Map<String, Object> value, Duration ttl) {
    put("refresh", tokenHash, value, ttl);
    if (userId != null && !userId.isBlank()) {
      String idxKey = key("refresh_idx", userId);
      redis.opsForSet().add(idxKey, tokenHash);
      Duration idxTtl = (ttl != null ? ttl.plusDays(1) : Duration.ofDays(8));
      redis.expire(idxKey, idxTtl);
    }
  }

  @Override
  public void revokeUserTokens(String userId) {
    if (userId == null || userId.isBlank()) return;
    String idxKey = key("refresh_idx", userId);
    Set<String> members = redis.opsForSet().members(idxKey);
    if (members != null && !members.isEmpty()) {
      var keysToDelete = members.stream().map(h -> key("refresh", h)).toList();
      redis.delete(keysToDelete);
    }
    redis.delete(idxKey);
  }

  @Override
  public void putResetToken(
      String emailHash, String requestId, Map<String, Object> value, Duration ttl) {
    String idxKey = key("passwordreset_email", emailHash);
    String prevId = redis.opsForValue().getAndSet(idxKey, requestId);
    if (ttl != null && !ttl.isZero() && !ttl.isNegative()) {
      redis.expire(idxKey, ttl);
    }
    if (prevId != null && !prevId.equals(requestId)) {
      remove("passwordreset", prevId);
    }
    put("passwordreset", requestId, value, ttl);
  }
}
