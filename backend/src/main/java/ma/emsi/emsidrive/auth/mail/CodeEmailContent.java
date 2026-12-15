package ma.emsi.emsidrive.auth.mail;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import org.springframework.core.io.ClassPathResource;
import org.springframework.web.util.HtmlUtils;

/** Shared HTML and plain-text rendering for verification and reset codes. */
final class CodeEmailContent {

    private final String template;

    CodeEmailContent() {
        try {
            this.template = new ClassPathResource("mail/code.html").getContentAsString(StandardCharsets.UTF_8);
        } catch (IOException ex) {
            throw new UncheckedIOException("Code email template is missing", ex);
        }
    }

    String html(CodePurpose purpose, String fullName, String code, int minutes) {
        return render(template, purpose, fullName, code, minutes);
    }

    String brevoHtml(CodePurpose purpose, String fullName, String code, int minutes) {
        // The Brevo API does not use JavaMail's inline CID attachment mechanism.
        String withoutInlineLogo = template.replaceFirst("(?is)<td[^>]*>\\s*<img\\s+src=\"cid:emsidrive-logo\".*?</td>", "");
        return render(withoutInlineLogo, purpose, fullName, code, minutes);
    }

    private static String render(String template, CodePurpose purpose, String fullName, String code, int minutes) {
        // The code remains clearly visible in both HTML and text on every client.
        return template
                .replace("{{title}}", escape(purpose.title))
                .replace("{{intro}}", escape(purpose.intro))
                .replace("{{afterValidity}}", escape(purpose.afterValidity))
                .replace("{{notice}}", escape(purpose.notice))
                .replace("{{name}}", escape(fullName))
                .replace("{{code}}", code)
                .replace("{{minutes}}", Integer.toString(minutes));
    }

    String plainText(CodePurpose purpose, String fullName, String code, int minutes) {
        return """
                Bonjour %s,

                %s

                    %s

                Ce code est valable %s minutes et ne peut être utilisé qu'une seule fois.%s

                %s

                EMSIDrive - Le covoiturage entre étudiants EMSI
                """.formatted(fullName, purpose.intro, code, minutes, purpose.afterValidity, purpose.notice);
    }

    private static String escape(String text) {
        return HtmlUtils.htmlEscape(text, StandardCharsets.UTF_8.name());
    }
}
