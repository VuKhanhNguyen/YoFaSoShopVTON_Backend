package com.yofaso.shop.chat;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import com.yofaso.shop.common.Db;
import com.yofaso.shop.common.Problem;
import jakarta.mail.Session;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.security.authentication.TestingAuthenticationToken;

class SupportEmailControllerTest {

  @Test
  void authenticatedCustomerUsesAccountEmailAsReplyToAndSendsToShop() throws Exception {
    Db db = mock(Db.class);
    when(db.rows(contains("FROM NguoiDung"), eq("ND00000011")))
        .thenReturn(
            List.of(
                Map.of(
                    "HoVaTen", "Nguyễn Khách",
                    "Email", "thptnth12.1@gmail.com",
                    "SoDienThoai", "0912345678")));

    JavaMailSender mailSender = mock(JavaMailSender.class);
    MimeMessage mime = new MimeMessage((Session) null);
    when(mailSender.createMimeMessage()).thenReturn(mime);

    SupportEmailController controller =
        new SupportEmailController(
            db, mailSender, true, "nguyenvukhanh392@gmail.com", "nguyenvukhanh392@gmail.com");

    var auth = new TestingAuthenticationToken("ND00000011", null, "ROLE_CUSTOMER");
    var req =
        new SupportEmailController.SupportEmailRequest(
            "ignored-client@example.com",
            "Ignored",
            "[YoFaSo Shop]\r\nHỏi size",
            "Chào shop <script>alert(1)</script>");

    Map<String, Object> resp = controller.sendSupportEmail(auth, req);

    assertEquals(true, resp.get("sent"));
    assertEquals("thptnth12.1@gmail.com", resp.get("from"));
    assertEquals("nguyenvukhanh392@gmail.com", resp.get("to"));
    assertEquals("[YoFaSo Shop] Hỏi size", resp.get("subject"));

    ArgumentCaptor<MimeMessage> captor = ArgumentCaptor.forClass(MimeMessage.class);
    verify(mailSender, times(1)).send(captor.capture());
    MimeMessage sent = captor.getValue();
    assertEquals("nguyenvukhanh392@gmail.com", ((InternetAddress) sent.getAllRecipients()[0]).getAddress());
    assertEquals("thptnth12.1@gmail.com", ((InternetAddress) sent.getReplyTo()[0]).getAddress());
    assertEquals("[YoFaSo Shop] Hỏi size", sent.getSubject());
  }

  @Test
  void guestWithoutValidEmailIsRejected() {
    Db db = mock(Db.class);
    JavaMailSender mailSender = mock(JavaMailSender.class);
    SupportEmailController controller =
        new SupportEmailController(
            db, mailSender, true, "nguyenvukhanh392@gmail.com", "nguyenvukhanh392@gmail.com");

    var req =
        new SupportEmailController.SupportEmailRequest(
            "not-an-email", "Khách", "Hỗ trợ", "Cần tư vấn size");

    Problem ex = assertThrows(Problem.class, () -> controller.sendSupportEmail(null, req));
    assertEquals(422, ex.status);
    assertEquals("SENDER_EMAIL_INVALID", ex.code);
    verify(mailSender, never()).send(any(MimeMessage.class));
  }
}
