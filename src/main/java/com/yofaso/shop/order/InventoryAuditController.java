package com.yofaso.shop.order;

import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Problem;
import com.yofaso.shop.notification.NotificationService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import tools.jackson.databind.json.JsonMapper;

/** Quản lý phiếu kiểm kê kho trên bảng PhieuKiemKeKho (MySQL), sinh mã KK00000001. */
@RestController
@RequestMapping("/api/v1/staff/inventory/audits")
public class InventoryAuditController {
  private final Db db;
  private final InventoryService inventory;
  private final NotificationService notifications;
  private final JsonMapper json;

  public InventoryAuditController(
      Db db, InventoryService inventory, NotificationService notifications) {
    this(db, inventory, notifications, JsonMapper.builder().build());
  }

  @Autowired
  public InventoryAuditController(
      Db db, InventoryService inventory, NotificationService notifications, JsonMapper json) {
    this.db = db;
    this.inventory = inventory;
    this.notifications = notifications;
    this.json = json != null ? json : JsonMapper.builder().build();
  }

  public record Count(@NotBlank @Size(max = 20) String variantId,
      @Min(0) @Max(1000000000) int counted, @Min(0) int book, @Min(0) long revision) {}

  public record Draft(@NotBlank @Size(max = 255) String reason,
      @NotEmpty @Size(max = 500) List<@NotNull @Valid Count> lines) {}

  @PostMapping
  @Transactional
  @PreAuthorize("hasAnyRole('SHOP_ADMIN','STAFF_WAREHOUSE')")
  public Map<String, Object> submit(@Valid @RequestBody Draft body, Authentication actor) {
    var lines = new TreeMap<String, Map<String, Object>>();
    for (var line : body.lines()) {
      Problem.require(line.counted() != line.book() && !lines.containsKey(line.variantId()),
          422, "AUDIT_LINE_INVALID", "Dòng kiểm kê phải có chênh lệch và SKU duy nhất.");
      lines.put(line.variantId(), Db.row("variantId", line.variantId(),
          "counted", line.counted(), "book", line.book(), "revision", line.revision()));
    }
    String id = db.nextId("KK");
    var orderedLines = new ArrayList<>(lines.values());
    db.exec(
        "INSERT INTO PhieuKiemKeKho(MaPhieuKiemKe,LyDoKiemKe,ChiTietKiemKe,TrangThai,MaNguoiLap)"
            + " VALUES(?,?,?,'CHO_DUYET',?)",
        id,
        body.reason(),
        json.writeValueAsString(orderedLines),
        actor.getName());
    notifications.notifyAdmins(
        "Phiếu kiểm kê kho mới #" + id,
        "Nhân viên kho gửi phiếu kiểm kê (" + lines.size() + " SKU lệch): " + body.reason(),
        "CANH_BAO_KHO",
        "/admin/dashboard?tab=governance&view=stock");
    return Db.row(
        "id", id,
        "reason", body.reason(),
        "author", actor.getName(),
        "createdAt", java.time.Instant.now().toString(),
        "status", "PENDING",
        "lines", orderedLines);
  }

  @GetMapping
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  public List<Map<String, Object>> list() {
    var posted = new HashSet<>(db.rows("SELECT DISTINCT MaThamChieu AS id FROM BienDongKho"
        + " WHERE LoaiBienDong='KIEM_KE_CAN_KHO' AND MaThamChieu LIKE 'KK%'")
        .stream().map(row -> Db.text(row, "id")).toList());
    var rows = db.rows(
        "SELECT MaPhieuKiemKe AS id, LyDoKiemKe AS reason, ChiTietKiemKe AS linesJson,"
            + " TrangThai AS dbStatus, MaNguoiLap AS author, MaNguoiDuyet AS reviewer,"
            + " ThoiGianTao AS createdAt, ThoiGianDuyet AS reviewedAt"
            + " FROM PhieuKiemKeKho ORDER BY ThoiGianTao DESC, MaPhieuKiemKe DESC");
    return rows.stream().map(r -> toApiRow(r, posted.contains(Db.text(r, "id")))).toList();
  }

  @PostMapping("/{id}/approve")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  @Transactional
  public Map<String, Object> approve(@PathVariable String id, Authentication actor) {
    var draft = db.one(
        "SELECT MaPhieuKiemKe AS id, LyDoKiemKe AS reason, ChiTietKiemKe AS linesJson,"
            + " TrangThai AS dbStatus, MaNguoiLap AS author"
            + " FROM PhieuKiemKeKho WHERE MaPhieuKiemKe=? FOR UPDATE",
        id);
    var lines = parseLines(draft.get("linesJson"));
    // Lock every SKU in deterministic order before validating snapshot.
    var stocks = new ArrayList<Map<String, Object>>();
    for (var line : lines) {
      stocks.add(db.one("SELECT SoLuongTonKho FROM BienTheSanPham WHERE MaBienThe=? FOR UPDATE",
          line.get("variantId")));
    }
    Problem.require("CHO_DUYET".equals(Db.text(draft, "dbStatus")),
        409, "AUDIT_CLOSED", "Phiếu đã được xử lý.");
    if (posted(id)) {
      db.exec(
          "UPDATE PhieuKiemKeKho SET TrangThai='DA_DUYET', MaNguoiDuyet=?, ThoiGianDuyet=CURRENT_TIMESTAMP"
              + " WHERE MaPhieuKiemKe=?",
          actor.getName(),
          id);
      return Map.of("status", "APPROVED");
    }
    for (int i = 0; i < lines.size(); i++) {
      var line = lines.get(i);
      int book = ((Number) line.get("book")).intValue();
      int counted = ((Number) line.get("counted")).intValue();
      String variant = Db.text(line, "variantId");
      Problem.require(((Number) stocks.get(i).get("SoLuongTonKho")).intValue() == book
          && db.count("SELECT COUNT(*) FROM BienDongKho WHERE MaBienThe=?", variant)
              == ((Number) line.get("revision")).longValue(),
          409, "AUDIT_STALE", "SKU đã biến động. Hãy kiểm đếm lại và lập phiếu mới.");
      inventory.move(variant, counted - book, "KIEM_KE_CAN_KHO", id, actor.getName(), Db.text(draft, "reason"));
    }
    db.exec(
        "UPDATE PhieuKiemKeKho SET TrangThai='DA_DUYET', MaNguoiDuyet=?, ThoiGianDuyet=CURRENT_TIMESTAMP"
            + " WHERE MaPhieuKiemKe=?",
        actor.getName(),
        id);
    String authorId = Db.text(draft, "author");
    if (!authorId.isBlank() && !authorId.equals(actor.getName())) {
      notifications.notifyUser(
          authorId,
          "Phiếu kiểm kê #" + id + " đã được duyệt",
          "Chủ shop đã phê duyệt và cân kho tự động cho phiếu kiểm kê #" + id + " (" + lines.size() + " SKU).",
          "CANH_BAO_KHO",
          "/warehouse/fulfillment?tab=audit");
    }
    return Map.of("status", "APPROVED");
  }

  @PostMapping("/{id}/reject")
  @PreAuthorize("hasRole('SHOP_ADMIN')")
  @Transactional
  public Map<String, Object> reject(@PathVariable String id, Authentication actor) {
    var draft = db.one(
        "SELECT MaPhieuKiemKe AS id, ChiTietKiemKe AS linesJson, TrangThai AS dbStatus, MaNguoiLap AS author"
            + " FROM PhieuKiemKeKho WHERE MaPhieuKiemKe=? FOR UPDATE",
        id);
    Problem.require("CHO_DUYET".equals(Db.text(draft, "dbStatus")) && !posted(id),
        409, "AUDIT_CLOSED", "Phiếu đã được xử lý.");
    db.exec(
        "UPDATE PhieuKiemKeKho SET TrangThai='TU_CHOI', MaNguoiDuyet=?, ThoiGianDuyet=CURRENT_TIMESTAMP"
            + " WHERE MaPhieuKiemKe=?",
        actor.getName(),
        id);
    String authorId = Db.text(draft, "author");
    if (!authorId.isBlank() && !authorId.equals(actor.getName())) {
      notifications.notifyUser(
          authorId,
          "Phiếu kiểm kê #" + id + " bị từ chối",
          "Chủ shop đã từ chối phiếu kiểm kê #" + id + ". Vui lòng kiểm đếm lại tồn kho thực tế và gửi phiếu mới.",
          "CANH_BAO_KHO",
          "/warehouse/fulfillment?tab=audit");
    }
    return Map.of("status", "REJECTED");
  }

  private Map<String, Object> toApiRow(Map<String, Object> row, boolean postedInLedger) {
    String dbStatus = Db.text(row, "dbStatus");
    String apiStatus = postedInLedger ? "APPROVED" : switch (dbStatus) {
      case "DA_DUYET" -> "APPROVED";
      case "TU_CHOI" -> "REJECTED";
      default -> "PENDING";
    };
    var out = Db.row(
        "id", row.get("id"),
        "reason", row.get("reason"),
        "author", row.get("author"),
        "createdAt", row.get("createdAt") == null ? null : row.get("createdAt").toString(),
        "status", apiStatus,
        "lines", parseLines(row.get("linesJson")));
    if (row.get("reviewer") != null) out.put("reviewer", row.get("reviewer"));
    if (row.get("reviewedAt") != null) out.put("reviewedAt", row.get("reviewedAt").toString());
    return out;
  }

  @SuppressWarnings("unchecked")
  private List<Map<String, Object>> parseLines(Object raw) {
    if (raw == null) return List.of();
    if (raw instanceof List<?> list) return (List<Map<String, Object>>) list;
    try {
      return json.readValue(raw.toString(), List.class);
    } catch (Exception e) {
      return List.of();
    }
  }

  private boolean posted(String id) {
    return db.count("SELECT COUNT(*) FROM BienDongKho WHERE MaThamChieu=? AND LoaiBienDong='KIEM_KE_CAN_KHO'", id) > 0;
  }
}
