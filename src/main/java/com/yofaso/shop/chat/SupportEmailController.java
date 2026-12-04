package com.yofaso.shop.chat;

import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Problem;
import jakarta.mail.internet.InternetAddress;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.util.HtmlUtils;

/** Gửi email liên hệ CSKH từ ứng dụng, tự động gắn email tài khoản khách làm người gửi/Reply-To. */
@RestController
@RequestMapping("/api/v1")
public class SupportEmailController {
  private static final Logger log = LoggerFactory.getLogger(SupportEmailController.class);
  private static final Pattern EMAIL_RE = Pattern.compile("^[^@\\s\\r\\n]+@[^@\\s\\r\\n]+\\.[^@\\s\\r\\n]+$");

  @com.fasterxml.jackson.annotation.JsonIgnoreProperties(ignoreUnknown = true)
  public record SupportEmailRequest(
      @Size(max = 150) String senderEmail,
      @Size(max = 120) String senderName,
      @NotBlank @Size(max = 160) String subject,
      @NotBlank @Size(max = 3000) String message) {}

  private final Db db;
  private final JavaMailSender mailSender;
  private final boolean mailEnabled;
  private final String mailFrom;
  private final String supportEmail;

  public SupportEmailController(
      Db db,
      JavaMailSender mailSender,
      @Value("${app.mail.enabled:false}") boolean mailEnabled,
      @Value("${app.mail.from:}") String mailFrom,
      @Value("${app.support.email:nguyenvukhanh392@gmail.com}") String supportEmail) {
    this.db = db;
    this.mailSender = mailSender;
    this.mailEnabled = mailEnabled;
    this.mailFrom = mailFrom == null ? "" : mailFrom.trim();
    this.supportEmail = supportEmail == null ? "" : supportEmail.trim();
  }

  /** Gửi email hỗ trợ tới hộp thư CSKH; ưu tiên tuyệt đối email của tài khoản đang đăng nhập. */
  @PostMapping("/support/email")
  public Map<String, Object> sendSupportEmail(
      Authentication auth, @Valid @RequestBody SupportEmailRequest body) {
    Problem.require(
        mailEnabled && !mailFrom.isBlank() && !supportEmail.isBlank(),
        503,
        "MAIL_NOT_CONFIGURED",
        "Hệ thống gửi email CSKH hiện chưa được cấu hình SMTP.");

    String userId = (auth != null && auth.getName() != null && !auth.getName().isBlank()) ? auth.getName() : null;
    String accountEmail = "";
    String accountName = "";
    String accountPhone = "";
    if (userId != null) {
      var rows = db.rows("SELECT HoVaTen, Email, SoDienThoai FROM NguoiDung WHERE MaNguoiDung=?", userId);
      if (!rows.isEmpty()) {
        var r = rows.getFirst();
        accountEmail = Db.text(r, "Email").trim();
        accountName = Db.text(r, "HoVaTen").trim();
        accountPhone = Db.text(r, "SoDienThoai").trim();
      }
    }

    String inputEmail = body.senderEmail() == null ? "" : body.senderEmail().trim();
    String resolvedEmail = !accountEmail.isBlank() ? accountEmail : inputEmail;
    Problem.require(
        EMAIL_RE.matcher(resolvedEmail).matches(),
        422,
        "SENDER_EMAIL_INVALID",
        "Vui lòng cung cấp địa chỉ email hợp lệ của bạn để CSKH phản hồi.");

    String inputName = body.senderName() == null ? "" : body.senderName().trim();
    String resolvedName = stripLineBreaks(!accountName.isBlank() ? accountName : (!inputName.isBlank() ? inputName : "Khách hàng YoFaSo"));
    String cleanSubject = stripLineBreaks(body.subject().trim());
    String cleanMessage = body.message().trim();
    Problem.require(!cleanSubject.isBlank(), 422, "SUBJECT_REQUIRED", "Vui lòng nhập tiêu đề email.");
    Problem.require(!cleanMessage.isBlank(), 422, "MESSAGE_REQUIRED", "Vui lòng nhập nội dung cần hỗ trợ.");

    try {
      var mime = mailSender.createMimeMessage();
      var helper = new MimeMessageHelper(mime, true, StandardCharsets.UTF_8.name());
      // Gmail SMTP requires the authenticated mailbox as envelope From; put customer email in display name + Reply-To
      helper.setFrom(new InternetAddress(mailFrom, resolvedName + " (" + resolvedEmail + ")", StandardCharsets.UTF_8.name()));
      helper.setReplyTo(new InternetAddress(resolvedEmail, resolvedName, StandardCharsets.UTF_8.name()));
      helper.setTo(supportEmail);
      helper.setSubject(cleanSubject);

      String plain = buildPlainText(resolvedName, resolvedEmail, accountPhone, userId, cleanMessage);
      String html = buildHtml(resolvedName, resolvedEmail, accountPhone, userId, cleanSubject, cleanMessage);
      helper.setText(plain, html);
      mailSender.send(mime);
    } catch (Exception e) {
      log.warn("support_email_delivery_failed for userId={}: {}", userId, e.getMessage());
      throw new Problem(502, "MAIL_SEND_FAILED", "Không thể gửi email lúc này. Vui lòng thử lại sau.");
    }

    var res = new LinkedHashMap<String, Object>();
    res.put("sent", true);
    res.put("from", resolvedEmail);
    res.put("to", supportEmail);
    res.put("subject", cleanSubject);
    return res;
  }

  private static String stripLineBreaks(String raw) {
    return raw == null ? "" : raw.replaceAll("[\\r\\n]+", " ").trim();
  }

  private static String buildPlainText(
      String name, String email, String phone, String userId, String message) {
    var sb = new StringBuilder();
    sb.append("Yêu cầu hỗ trợ khách hàng từ ứng dụng YoFaSo Shop\n");
    sb.append("--------------------------------------------------\n");
    sb.append("Người gửi: ").append(name).append('\n');
    sb.append("Email khách hàng: ").append(email).append('\n');
    if (phone != null && !phone.isBlank()) sb.append("Số điện thoại: ").append(phone).append('\n');
    if (userId != null && !userId.isBlank()) sb.append("Mã tài khoản: ").append(userId).append('\n');
    sb.append("--------------------------------------------------\n\n");
    sb.append(message).append("\n\n");
    sb.append("(Bấm Reply/Trả lời để phản hồi trực tiếp tới ").append(email).append(")");
    return sb.toString();
  }

  private static String buildHtml(
      String name, String email, String phone, String userId, String subject, String message) {
    String safeName = HtmlUtils.htmlEscape(name);
    String safeEmail = HtmlUtils.htmlEscape(email);
    String safePhone = HtmlUtils.htmlEscape(phone == null ? "" : phone);
    String safeUserId = HtmlUtils.htmlEscape(userId == null ? "" : userId);
    String safeSubject = HtmlUtils.htmlEscape(subject);
    String safeMessage = HtmlUtils.htmlEscape(message).replace("\r\n", "\n").replace("\n", "<br/>");

    String extraMeta = "";
    if (!safePhone.isBlank()) extraMeta += "<div><strong>SĐT:</strong> " + safePhone + "</div>";
    if (!safeUserId.isBlank()) extraMeta += "<div><strong>Mã tài khoản:</strong> " + safeUserId + "</div>";

    return """
      <!doctype html><html lang="vi"><head><meta charset="UTF-8"></head>
      <body style="margin:0;background:#FAFAF9;font-family:Arial,Helvetica,sans-serif;color:#0F172A">
      <table role="presentation" width="100%%" cellpadding="0" cellspacing="0" style="background:#FAFAF9;padding:24px 12px"><tr><td align="center">
      <table role="presentation" width="560" cellpadding="0" cellspacing="0" style="width:100%%;max-width:560px;background:#FFFFFF;border:1px solid #E2E8F0;border-radius:14px;overflow:hidden">
      <tr><td style="padding:20px 24px;background:#0F172A;color:#FFFFFF"><div style="font-size:20px;letter-spacing:2px;font-weight:bold">YoFaSo<span style="color:#C5A880"> Shop</span></div><div style="font-size:12px;color:#CBD5E1;margin-top:4px">EMAIL HỖ TRỢ KHÁCH HÀNG</div></td></tr>
      <tr><td style="padding:24px">
      <div style="background:#F8FAFC;border:1px solid #E2E8F0;border-radius:10px;padding:12px 14px;font-size:13px;line-height:1.7;margin-bottom:16px">
        <div><strong>Từ khách hàng:</strong> %s</div>
        <div><strong>Email phản hồi:</strong> <a href="mailto:%s" style="color:#0F172A">%s</a></div>
        %s
      </div>
      <div style="font-size:15px;font-weight:bold;margin-bottom:10px">%s</div>
      <div style="font-size:14px;line-height:1.7;color:#334155">%s</div>
      <p style="margin-top:20px;padding-top:14px;border-top:1px solid #E2E8F0;font-size:12px;color:#64748B">Bấm <strong>Trả lời (Reply)</strong> để gửi phản hồi trực tiếp tới <strong>%s</strong>.</p>
      </td></tr></table>
      </td></tr></table></body></html>
      """.formatted(safeName, safeEmail, safeEmail, extraMeta, safeSubject, safeMessage, safeEmail);
  }
}
