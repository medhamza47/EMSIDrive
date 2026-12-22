package ma.emsi.emsidrive.auth.mail;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import java.time.Duration;
import org.springframework.mail.MailPreparationException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;

/**
 * Sends a code as a branded HTML email (green and white, logo inline) with a plain
 * text alternative for mail apps that do not render HTML.
 */
public class SmtpCodeMailer implements CodeMailer {

    static final String LOGO_CONTENT_ID = "emsidrive-logo";

    private final JavaMailSender sender;
    private final String from;
    private final CodeEmailContent content = new CodeEmailContent();

    public SmtpCodeMailer(JavaMailSender sender, String from) {
        this.sender = sender;
        this.from = from;
    }

    @Override
    public void sendCode(CodePurpose purpose, String email, String fullName, String code, Duration validity) {
        int minutes = Math.toIntExact(validity.toMinutes());
        try {
            MimeMessage message = sender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, MimeMessageHelper.MULTIPART_MODE_MIXED_RELATED, "UTF-8");
            helper.setFrom(from);
            helper.setTo(email);
            helper.setSubject(purpose.subject);
            helper.setText(content.plainText(purpose, fullName, code, minutes), content.html(purpose, fullName, code, minutes));
            helper.addInline(LOGO_CONTENT_ID, new org.springframework.core.io.ClassPathResource("mail/logo.jpg"), "image/jpeg");
            sender.send(message);
        } catch (MessagingException ex) {
            throw new MailPreparationException("Code email could not be built", ex);
        }
    }
}
