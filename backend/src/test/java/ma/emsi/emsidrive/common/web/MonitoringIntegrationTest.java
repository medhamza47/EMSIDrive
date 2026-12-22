package ma.emsi.emsidrive.common.web;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.actuate.observability.AutoConfigureObservability;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.boot.test.web.server.LocalManagementPort;
import org.springframework.http.HttpStatus;
import org.springframework.test.annotation.DirtiesContext;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import static org.assertj.core.api.Assertions.assertThat;

/** Uses the same management settings as the containers. */
@Testcontainers
@DirtiesContext
@AutoConfigureObservability(tracing = false)
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "management.server.port=0",
        "management.endpoints.web.exposure.include=health,prometheus"})
class MonitoringIntegrationTest {
    @Container
    static final PostgreSQLContainer<?> POSTGRES = new PostgreSQLContainer<>("postgres:16-alpine");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", POSTGRES::getJdbcUrl);
        registry.add("spring.datasource.username", POSTGRES::getUsername);
        registry.add("spring.datasource.password", POSTGRES::getPassword);
    }

    @Autowired TestRestTemplate client;
    @LocalManagementPort int managementPort;

    @Test
    void privatePortServesUsageMetrics() {
        var metrics = client.getForEntity("http://localhost:" + managementPort + "/actuator/prometheus", String.class);
        assertThat(metrics.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(metrics.getBody()).contains("emsidrive_users 0.0", "jvm_memory_used_bytes");
    }

    @Test
    void publicPortDoesNotServeMetrics() {
        var response = client.getForEntity("/actuator/prometheus", String.class);
        assertThat(response.getStatusCode().is2xxSuccessful()).isFalse();
        assertThat(String.valueOf(response.getBody())).doesNotContain("jvm_memory_used_bytes");
    }

    @Test
    void readinessProbeIsOpen() {
        var ready = client.getForEntity("http://localhost:" + managementPort + "/actuator/health/readiness", String.class);
        assertThat(ready.getStatusCode()).isEqualTo(HttpStatus.OK);
    }
}
