package com.yofaso.shop.config;

import com.yofaso.shop.common.EphemeralStore;
import com.yofaso.shop.common.InMemoryEphemeralStore;
import com.yofaso.shop.common.RedisEphemeralStore;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.core.StringRedisTemplate;
import tools.jackson.databind.json.JsonMapper;

/** Cấu hình chọn RedisEphemeralStore (Docker/Production) hoặc InMemoryEphemeralStore (dev/test local). */
@Configuration
public class EphemeralStoreConfig {

  @Bean
  @ConditionalOnProperty(name = "app.redis.enabled", havingValue = "true")
  public EphemeralStore redisEphemeralStore(
      StringRedisTemplate redis,
      JsonMapper json,
      @Value("${app.redis.prefix:yofaso:}") String prefix) {
    return new RedisEphemeralStore(redis, json, prefix);
  }

  @Bean
  @ConditionalOnProperty(name = "app.redis.enabled", havingValue = "false", matchIfMissing = true)
  public EphemeralStore inMemoryEphemeralStore() {
    return new InMemoryEphemeralStore();
  }
}
