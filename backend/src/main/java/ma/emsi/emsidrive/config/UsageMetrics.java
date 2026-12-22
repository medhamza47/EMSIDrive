package ma.emsi.emsidrive.config;

import io.micrometer.core.instrument.Gauge;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.binder.MeterBinder;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/** Publishes how much the application is used, read from the database at each scrape. */
@Component
class UsageMetrics implements MeterBinder {
    private static final Map<String, String> TABLES = Map.of(
            "emsidrive.users", "users",
            "emsidrive.ride.offers", "ride_offers",
            "emsidrive.ride.requests", "ride_requests",
            "emsidrive.bookings", "bookings",
            "emsidrive.reports", "reports");

    private final JdbcTemplate jdbc;

    UsageMetrics(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void bindTo(MeterRegistry registry) {
        TABLES.forEach((name, table) -> Gauge
                .builder(name, () -> jdbc.queryForObject("SELECT count(*) FROM " + table, Long.class))
                .description("Rows in " + table)
                .register(registry));
    }
}
