package com.yofaso.shop.common;

import java.time.Duration;
import java.util.Map;

/**
 * Kho lưu trữ trạng thái tạm có thời hạn TTL (Redis trên Docker/Production, RAM fallback khi dev/test).
 * Dùng cho refresh token, idempotency, OTP quên mật khẩu, cooldown, OAuth PKCE/code/link và tiến độ AI.
 */
public interface EphemeralStore {
  void put(String namespace, String key, Map<String, Object> value, Duration ttl);

  Map<String, Object> get(String namespace, String key);

  /** Đọc và xóa nguyên tử cho token dùng 1 lần (OAuth state, exchange code, link token). */
  Map<String, Object> consume(String namespace, String key);

  void patch(String namespace, String key, Duration ttl, Object... fields);

  void remove(String namespace, String key);

  /** Lưu refresh token kèm chỉ mục theo userId để thu hồi hàng loạt khi đổi mật khẩu/khóa tài khoản. */
  void putUserToken(String userId, String tokenHash, Map<String, Object> value, Duration ttl);

  void revokeUserTokens(String userId);

  /** Lưu mã OTP đặt lại mật khẩu và tự động vô hiệu hóa mã OTP cũ chưa hết hạn của cùng emailHash. */
  void putResetToken(String emailHash, String requestId, Map<String, Object> value, Duration ttl);
}
