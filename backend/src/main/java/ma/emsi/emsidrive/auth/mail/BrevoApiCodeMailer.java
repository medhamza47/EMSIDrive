package ma.emsi.emsidrive.auth.mail;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import org.springframework.http.MediaType;
import org.springframework.web.client.RestClient;

/** Sends transactional codes through Brevo's HTTPS API, which works on Railway Hobby. */
public class BrevoApiCodeMailer implements CodeMailer {

    private final RestClient client;
    private final CodeEmailContent content = new CodeEmailContent();
    private final Sender sender;

    public BrevoApiCodeMailer(String apiKey, String from) {
        if (apiKey == null || apiKey.isBlank()) {
            throw new IllegalArgumentException("Brevo API key must not be blank");
        }
        this.client = RestClient.builder()
                .baseUrl("https://api.brevo.com")
                .defaultHeader("api-key", apiKey)
                .defaultHeader("accept", MediaType.APPLICATION_JSON_VALUE)
                .build();
        this.sender = Sender.from(from);
    }

    @Override
    public void sendCode(CodePurpose purpose, String email, String fullName, String code, Duration validity) {
        int minutes = Math.toIntExact(validity.toMinutes());
        Map<String, Object> message = Map.of(
                "sender", Map.of("email", sender.email(), "name", sender.name()),
                "to", List.of(Map.of("email", email, "name", fullName)),
                "subject", purpose.subject,
                "htmlContent", content.brevoHtml(purpose, fullName, code, minutes),
                "textContent", content.plainText(purpose, fullName, code, minutes));

        client.post()
                .uri("/v3/smtp/email")
                .contentType(MediaType.APPLICATION_JSON)
                .body(message)
                .retrieve()
                .toBodilessEntity();
    }

    private record Sender(String email, String name) {
        static Sender from(String formatted) {
            var match = java.util.regex.Pattern.compile("^\\s*(.*?)\\s*<([^<>]+)>\\s*$").matcher(formatted);
            if (match.matches()) {
                return new Sender(match.group(2).trim(), match.group(1).trim());
            }
            return new Sender(formatted.trim(), "EMSIDrive");
        }
    }

}
