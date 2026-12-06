package com.yofaso.shop;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.yofaso.shop.common.Db;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

@SpringBootTest
class IdGenerationTest {
  @Autowired Db db;

  @DynamicPropertySource
  static void properties(DynamicPropertyRegistry r) {
    r.add("app.storage-root", () -> "./data/test-media/" + UUID.randomUUID());
  }

  @Test
  void testPrefixMapCoverage() {
    // 27 bảng có khóa chính đơn tự tăng trong ERD 30 bảng (+ QT, GD, HL, KK, PA, TC, DV đều 8 chữ số)
    assertEquals(27, Db.PREFIX_MAP.size());
    for (String p : List.of("DC", "ND", "LK", "DT", "DH", "SP", "BT", "TN", "QT", "GD", "HL", "KK", "PA", "TC", "DV")) {
      assertTrue(Db.PREFIX_MAP.containsKey(p), "Thiếu prefix: " + p);
    }
    for (String p : List.of("QT", "GD", "HL", "KK", "PA", "TC", "DV")) {
      assertEquals(8, Db.PREFIX_MAP.get(p).digits(), "Prefix mới phải dùng 8 chữ số: " + p);
    }
  }

  @Test
  void testNextIdSequentialFormat() {
    String id1 = db.nextId("DC");
    String id2 = db.nextId("DC");

    assertNotNull(id1);
    assertNotNull(id2);
    assertTrue(id1.matches("^DC\\d{8}$"), "Mã sổ địa chỉ phải có dạng DC + 8 chữ số: " + id1);
    assertTrue(id2.matches("^DC\\d{8}$"), "Mã sổ địa chỉ phải có dạng DC + 8 chữ số: " + id2);

    long num1 = Long.parseLong(id1.substring(2));
    long num2 = Long.parseLong(id2.substring(2));
    assertEquals(num1 + 1, num2, "Hai mã sinh liên tiếp phải tăng dần đúng 1 đơn vị");
  }

  @Test
  void testOrderAndInventoryPrefixFormats() {
    String dh = db.nextId("DH");
    assertTrue(dh.matches("^DH\\d{8}$"), "Mã đơn hàng phải có dạng DH + 8 chữ số: " + dh);

    String dm = db.nextId("DM");
    assertTrue(dm.matches("^DM\\d{6}$"), "Mã danh mục phải có dạng DM + 6 chữ số: " + dm);

    String km = db.nextId("KM");
    assertTrue(km.matches("^KM\\d{6}$"), "Mã khuyến mãi phải có dạng KM + 6 chữ số: " + km);

    for (String p : List.of("QT", "GD", "HL", "KK", "PA", "TC", "DV")) {
      String generated = db.nextId(p);
      assertTrue(generated.matches("^" + p + "\\d{8}$"), "Mã mới sai định dạng 8 chữ số: " + generated);
    }
  }
}
