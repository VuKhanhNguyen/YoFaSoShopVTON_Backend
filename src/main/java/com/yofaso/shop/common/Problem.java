package com.yofaso.shop.common;

import java.util.Map;

/** Lỗi nghiệp vụ có mã ổn định, không gửi SQL/secret ra response. */
public class Problem extends RuntimeException {
  public final int status;
  public final String code;
  public final Map<String, Object> details;

  /** Tạo lỗi nghiệp vụ để handler đổi thành HTTP tương ứng. */
  public Problem(int status, String code, String message) {
    this(status, code, message, Map.of());
  }

  /** Tạo lỗi nghiệp vụ kèm chi tiết có cấu trúc an toàn cho client (VD: availableStock, variantId). */
  public Problem(int status, String code, String message, Map<String, Object> details) {
    super(message);
    this.status = status;
    this.code = code;
    this.details = details == null ? Map.of() : details;
  }

  /** Dừng thao tác khi điều kiện nghiệp vụ không đạt. */
  public static void require(boolean condition, int status, String code, String message) {
    if (!condition) throw new Problem(status, code, message);
  }

  /** Dừng thao tác khi điều kiện nghiệp vụ không đạt, kèm details có cấu trúc. */
  public static void require(
      boolean condition, int status, String code, String message, Map<String, Object> details) {
    if (!condition) throw new Problem(status, code, message, details);
  }
}
