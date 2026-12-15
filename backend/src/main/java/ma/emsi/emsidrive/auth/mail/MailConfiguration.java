package ma.emsi.emsidrive.auth.mail;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.mail.javamail.JavaMailSender;

/** Selects Brevo's HTTPS API when configured, otherwise falls back to SMTP. */
@Configuration
public class MailConfiguration {

    private static final Logger log = LoggerFactory.getLogger(MailConfiguration.class);

    @Bean
    CodeMailer codeMailer(
            ObjectProvider<JavaMailSender> sender,
            @Value("${app.mail.from:EMSIDrive <no-reply@emsidrive.local>}") String from,
            @Value("${app.mail.brevo-api-key:}") String brevoApiKey) {
        if (!brevoApiKey.isBlank()) {
            return new BrevoApiCodeMailer(brevoApiKey, from);
        }
        JavaMailSender smtp = sender.getIfAvailable();
        if (smtp != null) {
            return new SmtpCodeMailer(smtp, from);
        }
        log.warn("spring.mail.host is not set: emailed codes will not be delivered");
        return (purpose, email, fullName, code, validity) ->
                log.warn("{} code requested but no mail server is configured", purpose);
    }
}
