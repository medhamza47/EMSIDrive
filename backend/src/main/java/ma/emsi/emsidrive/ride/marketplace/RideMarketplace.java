package ma.emsi.emsidrive.ride.marketplace;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.LinkedHashMap;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.ReviewInput;
import ma.emsi.emsidrive.common.exception.ApiException;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.Kind;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.ListingInput;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.Point;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.Vehicle;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.TripState;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.LiveLocation;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.ListingUpdate;
import ma.emsi.emsidrive.ride.marketplace.RideMarketplaceController.TripAction;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class RideMarketplace {
    private static final String TRIP_COLUMNS = """
            b.id, b.ride_offer_id, b.ride_request_id, b.passenger_id, o.driver_id, o.driver_id = ? AS is_driver,
            o.started_at, o.completed_at, b.cancelled_at,
            o.vehicle_id, o.vehicle_brand, o.vehicle_model, o.vehicle_color, o.vehicle_preference,
            CASE WHEN b.status = 'CONFIRMED' AND o.status = 'ONGOING' THEN 'ONGOING'
                 ELSE b.status END AS status,
            CASE WHEN b.passenger_id = ? THEN driver.full_name ELSE passenger.full_name END AS partner,
            CASE WHEN b.status='CONFIRMED' THEN
                CASE WHEN o.driver_id = ? THEN passenger.phone_number ELSE driver.phone_number END
                END AS partner_phone,
            o.origin_label, o.destination_label, o.origin_latitude, o.origin_longitude,
            o.destination_latitude, o.destination_longitude,
            extract(epoch FROM o.departure_time) * 1000 AS departure,
            b.tracking_state, extract(epoch FROM b.tracking_updated_at)*1000 AS state_updated_at,
            extract(epoch FROM b.live_captured_at)*1000 AS live_updated_at,
            b.live_accuracy, b.live_heading,
            CASE WHEN b.status='CONFIRMED' AND b.live_at > now() - interval '30 seconds'
                AND b.live_captured_at > now() - interval '30 seconds' THEN b.live_latitude END AS live_latitude,
            CASE WHEN b.status='CONFIRMED' AND b.live_at > now() - interval '30 seconds'
                AND b.live_captured_at > now() - interval '30 seconds' THEN b.live_longitude END AS live_longitude
            """;
    private static final String TRIP_FROM = """
            FROM bookings b JOIN ride_offers o ON o.id = b.ride_offer_id
            JOIN users driver ON driver.id = o.driver_id
            JOIN users passenger ON passenger.id = b.passenger_id
            WHERE o.marketplace
              AND (o.driver_id = ? OR b.passenger_id = ?)
            """;

    private final JdbcTemplate jdbc;
    private final MarrakechArea area;

    public RideMarketplace(JdbcTemplate jdbc, MarrakechArea area) {
        this.jdbc = jdbc;
        this.area = area;
    }

    @Transactional
    public UUID publish(UUID user, ListingInput input) {
        validatePrice(input);
        var route = route(input);
        var vehicle = selectedVehicle(user, input);
        Kind kind = input.kind();
        String priceColumn = kind == Kind.OFFER ? ", price_per_seat" : "";
        String pricePlaceholder = kind == Kind.OFFER ? ", ?" : "";
        Object[] parameters = kind == Kind.OFFER
                ? new Object[] { user, route.originLabel(), route.destinationLabel(),
                        route.origin().latitude(), route.origin().longitude(),
                        route.destination().latitude(), route.destination().longitude(),
                        input.departure(), input.seats(), input.vehicle().name(), input.notes(),
                        input.pricePerSeat() }
                : new Object[] { user, route.originLabel(), route.destinationLabel(),
                        route.origin().latitude(), route.origin().longitude(),
                        route.destination().latitude(), route.destination().longitude(),
                        input.departure(), input.seats(), input.vehicle().name(), input.notes() };
        UUID id = jdbc.queryForObject("""
                INSERT INTO %s (%s, origin_label, destination_label, origin_latitude, origin_longitude,
                    destination_latitude, destination_longitude, departure_time, %s,
                    vehicle_preference, notes%s, marketplace)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?%s, TRUE) RETURNING id
                """.formatted(table(kind), owner(kind), seats(kind), priceColumn, pricePlaceholder),
                UUID.class, parameters);
        if (kind == Kind.OFFER) saveVehicle(id, input.vehicleId(), vehicle);
        return id;
    }

    private Map<String, Object> selectedVehicle(UUID user, ListingInput input) {
        if (input.vehicleId() == null) return Map.of();
        if (input.kind() != Kind.OFFER) {
            throw ApiException.badRequest("INVALID_VEHICLE", "Only offers can select a vehicle");
        }
        var rows = jdbc.queryForList("SELECT * FROM vehicles WHERE id = ? AND owner_id = ? AND active FOR SHARE",
                input.vehicleId(), user);
        if (rows.isEmpty()) throw ApiException.badRequest("INVALID_VEHICLE", "Select an active vehicle belonging to your account");
        var vehicle = rows.get(0);
        String type = "MOTO".equals(vehicle.get("type")) ? "MOTO" : "CAR";
        if (!type.equals(input.vehicle().name()) || input.seats() > ((Number) vehicle.get("seats")).intValue()) {
            throw ApiException.badRequest("INVALID_VEHICLE", "Vehicle type or passenger capacity does not match the offer");
        }
        return vehicle;
    }

    private void saveVehicle(UUID offer, UUID vehicleId, Map<String, Object> vehicle) {
        jdbc.update("UPDATE ride_offers SET vehicle_id = ?, vehicle_brand = ?, vehicle_model = ?, vehicle_color = ? WHERE id = ?",
                vehicleId, vehicle.get("brand"), vehicle.get("model"), vehicle.get("color"), offer);
    }

    private record Route(String originLabel, String destinationLabel, Point origin, Point destination) {}

    private Route route(ListingInput input) {
        if (!area.contains(input.point())) {
            throw ApiException.badRequest("OUTSIDE_MARRAKECH", "City point is outside Marrakech");
        }
        if (input.vehicle() == Vehicle.MOTO && input.seats() != 1) {
            throw ApiException.badRequest("INVALID_SEAT_COUNT", "A motorcycle has one passenger seat");
        }
        String campus = "EMSI Marrakech " + switch (input.campus()) {
            case TARGA -> "Targa";
            case CENTRE -> "Centre";
        };
        Point campusPoint = switch (input.campus()) {
            case TARGA -> new Point(new BigDecimal("31.6529961"), new BigDecimal("-8.0603932"));
            case CENTRE -> new Point(new BigDecimal("31.6535903"), new BigDecimal("-8.0214513"));
        };
        Point origin = input.toCampus() ? input.point() : campusPoint;
        Point destination = input.toCampus() ? campusPoint : input.point();
        return new Route(input.toCampus() ? "Marrakech" : campus,
                input.toCampus() ? campus : "Marrakech", origin, destination);
    }

    @Transactional
    public void updateListing(UUID user, Kind kind, UUID id, ListingUpdate update) {
        lockOwnedListing(user, kind, id);
        var current = listing(user, kind, id);
        if (!Boolean.TRUE.equals(current.get("can_edit")) || update.listing().kind() != kind) {
            throw ApiException.conflict("LISTING_LOCKED", "Only an upcoming listing without reservations can be edited");
        }
        if (!update.revision().equals(current.get("revision"))) {
            throw ApiException.conflict("STALE_LISTING", "Listing changed; reload it before editing");
        }
        var input = update.listing();
        validatePrice(input);
        var route = route(input);
        var vehicle = selectedVehicle(user, input);
        if (kind == Kind.OFFER) {
            jdbc.update("""
                    UPDATE %s SET origin_label = ?, destination_label = ?, origin_latitude = ?, origin_longitude = ?,
                        destination_latitude = ?, destination_longitude = ?, departure_time = ?, %s = ?,
                        vehicle_preference = ?, notes = ?, price_per_seat = ?, updated_at = clock_timestamp() WHERE id = ?
                    """.formatted(table(kind), seats(kind)), route.originLabel(), route.destinationLabel(),
                    route.origin().latitude(), route.origin().longitude(), route.destination().latitude(),
                    route.destination().longitude(), input.departure(), input.seats(), input.vehicle().name(),
                    input.notes(), input.pricePerSeat(), id);
        } else {
            jdbc.update("""
                    UPDATE %s SET origin_label = ?, destination_label = ?, origin_latitude = ?, origin_longitude = ?,
                        destination_latitude = ?, destination_longitude = ?, departure_time = ?, %s = ?,
                        vehicle_preference = ?, notes = ?, updated_at = clock_timestamp() WHERE id = ?
                    """.formatted(table(kind), seats(kind)), route.originLabel(), route.destinationLabel(),
                    route.origin().latitude(), route.origin().longitude(), route.destination().latitude(),
                    route.destination().longitude(), input.departure(), input.seats(), input.vehicle().name(),
                    input.notes(), id);
        }
        if (kind == Kind.OFFER) saveVehicle(id, input.vehicleId(), vehicle);
    }

    private void validatePrice(ListingInput input) {
        if (input.kind() == Kind.OFFER
                && (input.pricePerSeat() == null || input.pricePerSeat().signum() <= 0)) {
            throw ApiException.badRequest("INVALID_PRICE", "Offer price must be greater than zero");
        }
    }

    private void lockOwnedListing(UUID user, Kind kind, UUID id) {
        first(jdbc.queryForList("SELECT id FROM " + table(kind) + " WHERE id = ? AND "
                + owner(kind) + " = ? AND marketplace FOR UPDATE", id, user));
    }

    public List<Map<String, Object>> listings(UUID user, Kind kind) {
        return listings(user, kind, false);
    }

    public List<Map<String, Object>> listings(UUID user, Kind kind, boolean mine) {
        if (mine) {
            String filter = kind == Kind.OFFER
                    ? " AND NOT EXISTS (SELECT 1 FROM bookings b WHERE b.ride_offer_id = r.id AND b.ride_request_id IS NOT NULL)"
                    : "";
            return jdbc.queryForList(listingQuery(kind) + " AND r." + owner(kind) + " = ?" + filter
                    + " ORDER BY r.departure_time DESC, r.id LIMIT 100", user, user, user);
        }
        String excludeOwner = kind == Kind.OFFER ? " AND r." + owner(kind) + " <> ?" : "";
        String sql = listingQuery(kind) + """
                AND u.enabled AND r.status = ? AND r.departure_time > now()
                AND r.%s > 0
                AND NOT EXISTS (SELECT 1 FROM bookings b
                    WHERE b.ride_offer_id = r.id AND b.passenger_id = ? AND b.status = 'CONFIRMED')
                %s
                ORDER BY r.departure_time, r.id LIMIT 100
                """.formatted(seats(kind), excludeOwner);
        if (kind == Kind.OFFER) {
            return jdbc.queryForList(sql, user, user, openStatus(kind), user, user);
        }
        return jdbc.queryForList(sql, user, user, openStatus(kind), user);
    }

    public Map<String, Object> listing(UUID user, Kind kind, UUID id) {
        var result = first(jdbc.queryForList(listingQuery(kind) + " AND r.id = ?", user, user, id));
        if (Boolean.TRUE.equals(result.get("own"))) {
            result.putAll(jdbc.queryForMap("SELECT origin_latitude, origin_longitude, destination_latitude, "
                    + "destination_longitude FROM " + table(kind) + " WHERE id = ?", id));
        }
        return result;
    }

    private String listingQuery(Kind kind) {
        String vehicleColumns = kind == Kind.OFFER
                ? "r.vehicle_id, r.vehicle_brand, r.vehicle_model, r.vehicle_color, r.price_per_seat,"
                : "NULL::uuid AS vehicle_id, NULL::text AS vehicle_brand, NULL::text AS vehicle_model, NULL::text AS vehicle_color, NULL::numeric AS price_per_seat,";
        return """
                SELECT r.id, u.full_name AS author, r.%1$s = ? AS own, r.%2$s AS seats,
                    %6$s
                    (SELECT avg(score) FROM ratings WHERE target_id = u.id) AS author_rating,
                    (SELECT count(*) FROM ratings WHERE target_id = u.id) AS author_rating_count,
                    r.status, r.updated_at::text AS revision,
                    (r.status = '%3$s' AND r.departure_time > now()
                        AND NOT EXISTS (SELECT 1 FROM bookings b WHERE %5$s)) AS can_edit,
                    (r.status IN ('OPEN', 'FULL', 'PENDING', 'MATCHED')
                        AND NOT EXISTS (SELECT 1 FROM bookings b JOIN ride_offers o ON o.id = b.ride_offer_id
                            WHERE %5$s AND b.status = 'CONFIRMED' AND o.status = 'ONGOING')) AS can_cancel,
                    r.origin_label, r.destination_label, r.notes, r.vehicle_preference,
                    extract(epoch FROM r.departure_time) * 1000 AS departure,
                    CASE WHEN r.origin_label = 'Marrakech' THEN round(r.origin_latitude, 3)
                         ELSE r.origin_latitude END AS origin_latitude,
                    CASE WHEN r.origin_label = 'Marrakech' THEN round(r.origin_longitude, 3)
                         ELSE r.origin_longitude END AS origin_longitude,
                    CASE WHEN r.destination_label = 'Marrakech' THEN round(r.destination_latitude, 3)
                         ELSE r.destination_latitude END AS destination_latitude,
                    CASE WHEN r.destination_label = 'Marrakech' THEN round(r.destination_longitude, 3)
                         ELSE r.destination_longitude END AS destination_longitude,
                    (u.enabled AND r.%1$s <> ? AND r.status = '%3$s' AND r.%2$s > 0
                        AND r.departure_time > now()) AS can_accept
                FROM %4$s r JOIN users u ON u.id = r.%1$s WHERE r.marketplace
                """.formatted(owner(kind), seats(kind), openStatus(kind), table(kind),
                        kind == Kind.OFFER ? "b.ride_offer_id = r.id" : "b.ride_request_id = r.id", vehicleColumns);
    }

    @Transactional
    public UUID accept(UUID user, Kind kind, UUID id) {
        var row = first(jdbc.queryForList("""
                SELECT %s AS owner, %s AS seats, status, departure_time > now() AS upcoming
                FROM %s WHERE id = ? AND marketplace FOR UPDATE
                """.formatted(owner(kind), seats(kind), table(kind)), id));
        UUID owner = (UUID) row.get("owner");
        if (user.equals(owner)) {
            throw ApiException.conflict("OWN_LISTING", "Cannot accept your own listing");
        }
        var availableAccounts = jdbc.queryForList(
                "SELECT id FROM users WHERE id IN (?, ?) AND enabled ORDER BY id FOR SHARE", UUID.class, user, owner);
        if (availableAccounts.size() != 2) {
            throw ApiException.conflict("ACCOUNT_UNAVAILABLE", "A participant account is unavailable");
        }
        String existingQuery = kind == Kind.OFFER
                ? "SELECT id FROM bookings WHERE ride_offer_id = ? AND passenger_id = ? AND status = 'CONFIRMED'"
                : """
                  SELECT b.id FROM bookings b JOIN ride_offers o ON o.id = b.ride_offer_id
                  WHERE b.ride_request_id = ? AND o.driver_id = ? AND b.status = 'CONFIRMED'
                  """;
        var existing = jdbc.queryForList(existingQuery, UUID.class, id, user);
        if (!existing.isEmpty()) {
            return existing.get(0);
        }
        int available = ((Number) row.get("seats")).intValue();
        if (!openStatus(kind).equals(row.get("status")) || available < 1 || !Boolean.TRUE.equals(row.get("upcoming"))) {
            throw ApiException.conflict("LISTING_UNAVAILABLE", "Listing is no longer available");
        }

        UUID offer = id;
        UUID request = null;
        UUID passenger = user;
        int booked = 1;
        if (kind == Kind.REQUEST) {
            request = id;
            passenger = owner;
            booked = available;
            offer = jdbc.queryForObject("""
                    INSERT INTO ride_offers (driver_id, origin_label, origin_latitude, origin_longitude,
                        destination_label, destination_latitude, destination_longitude, departure_time,
                        available_seats, status, marketplace)
                    SELECT ?, origin_label, origin_latitude, origin_longitude, destination_label,
                        destination_latitude, destination_longitude, departure_time, 0, 'FULL', TRUE
                    FROM ride_requests WHERE id = ? RETURNING id
                    """, UUID.class, user, id);
            jdbc.update("UPDATE ride_requests SET status = 'MATCHED', updated_at = now() WHERE id = ?", id);
        } else {
            jdbc.update("""
                    UPDATE ride_offers SET available_seats = available_seats - 1, updated_at = now(),
                        status = CASE WHEN available_seats = 1 THEN 'FULL' ELSE 'OPEN' END
                    WHERE id = ?
                    """, id);
        }

        UUID booking = jdbc.queryForObject("""
                INSERT INTO bookings (ride_offer_id, passenger_id, ride_request_id, seats_booked, status)
                VALUES (?, ?, ?, ?, 'CONFIRMED') RETURNING id
                """, UUID.class, offer, passenger, request, booked);
        jdbc.update("""
                INSERT INTO notifications (user_id, type, title, body, reference_type, reference_id)
                SELECT ?, 'BOOKING', ?, full_name, 'BOOKING', ? FROM users WHERE id = ?
                """, owner, kind == Kind.REQUEST ? "REQUEST_ACCEPTED" : "OFFER_ACCEPTED", booking, user);
        notify(user, booking, "BOOKING_CONFIRMED", owner);
        return booking;
    }

    public List<Map<String, Object>> trips(UUID user) {
        return trips(user, false);
    }

    public List<Map<String, Object>> trips(UUID user, boolean history) {
        String statusFilter = history ? " AND b.status IN ('CANCELLED', 'COMPLETED', 'NO_SHOW')"
                : " AND b.status = 'CONFIRMED'";
        return jdbc.queryForList("SELECT " + TRIP_COLUMNS + TRIP_FROM + statusFilter
                + " ORDER BY o.departure_time DESC, b.id LIMIT 100", user, user, user, user, user);
    }

    public Map<String, Object> trip(UUID user, UUID id) {
        return first(jdbc.queryForList("SELECT " + TRIP_COLUMNS + TRIP_FROM + " AND b.id = ?",
                user, user, user, user, user, id));
    }

    @Transactional(readOnly = true)
    public Map<String, Object> summary(UUID user, UUID id) {
        var trip = trip(user, id);
        requireCompleted(trip);
        var booking = jdbc.queryForMap("""
                SELECT b.ride_offer_id, b.passenger_id, o.driver_id,
                    extract(epoch FROM (o.completed_at - o.started_at)) AS duration_seconds
                FROM bookings b JOIN ride_offers o ON o.id = b.ride_offer_id WHERE b.id = ?
                """, id);
        var result = new LinkedHashMap<String, Object>();
        result.put("trip", trip);
        result.put("duration_seconds", booking.get("duration_seconds"));
        result.put("participants", participants((UUID) booking.get("ride_offer_id")));
        result.put("my_review", jdbc.queryForList("""
                SELECT score, comment FROM ratings WHERE booking_id = ? AND author_id = ?
                ORDER BY created_at, id LIMIT 1
                """, id, user).stream().findFirst().orElse(null));
        var costs = jdbc.queryForList("SELECT id, total_cost, currency FROM fuel_splits WHERE ride_offer_id = ?",
                booking.get("ride_offer_id"));
        result.put("costs", costs.stream().findFirst().orElse(null));
        result.put("shares", costs.isEmpty() ? List.of() : jdbc.queryForList("""
                SELECT u.full_name AS name, s.amount, s.user_id = ? AS mine
                FROM fuel_shares s JOIN users u ON u.id = s.user_id WHERE s.fuel_split_id = ?
                ORDER BY s.user_id
                """, user, costs.get(0).get("id")));
        return result;
    }

    private List<Map<String, Object>> participants(UUID offer) {
        return jdbc.queryForList("""
                SELECT u.id, u.full_name AS name, TRUE AS is_driver, 1 AS seats
                FROM ride_offers o JOIN users u ON u.id = o.driver_id WHERE o.id = ?
                UNION ALL
                SELECT u.id, u.full_name AS name, FALSE AS is_driver, b.seats_booked AS seats
                FROM bookings b JOIN users u ON u.id = b.passenger_id
                WHERE b.ride_offer_id = ? AND b.status = 'COMPLETED'
                ORDER BY is_driver DESC, id
                """, offer, offer);
    }

    private static void requireCompleted(Map<String, Object> booking) {
        if (!"COMPLETED".equals(booking.get("status"))) {
            throw ApiException.conflict("TRIP_NOT_COMPLETED", "Complete the ride before opening its summary");
        }
    }

    @Transactional
    public void review(UUID user, UUID id, ReviewInput input) {
        var booking = lockTrip(user, id);
        requireCompleted(booking);
        String comment = input.comment() == null ? "" : input.comment().strip();
        var existing = jdbc.queryForList("SELECT score, coalesce(comment, '') AS comment FROM ratings "
                + "WHERE booking_id = ? AND author_id = ? ORDER BY created_at, id LIMIT 1", id, user);
        if (!existing.isEmpty()) {
            var previous = existing.get(0);
            if (((Number) previous.get("score")).intValue() != input.score() || !comment.equals(previous.get("comment"))) {
                throw ApiException.conflict("REVIEW_ALREADY_SUBMITTED", "A review has already been submitted");
            }
            return;
        }
        Object target = user.equals(booking.get("driver_id")) ? booking.get("passenger_id") : booking.get("driver_id");
        jdbc.update("""
                INSERT INTO ratings(booking_id, ride_offer_id, author_id, target_id, score, comment, marketplace_review)
                VALUES (?, ?, ?, ?, ?, ?, TRUE)
                """, id, booking.get("ride_offer_id"), user, target, input.score(), comment);
    }

    @Transactional
    public void costs(UUID user, UUID id, BigDecimal total) {
        var booking = lockTrip(user, id);
        requireCompleted(booking);
        if (!user.equals(booking.get("driver_id"))) {
            throw ApiException.forbidden("DRIVER_REQUIRED", "Only the driver can publish the ride costs");
        }
        UUID offer = (UUID) booking.get("ride_offer_id");
        var existing = jdbc.queryForList("SELECT total_cost FROM fuel_splits WHERE ride_offer_id = ?", offer);
        if (!existing.isEmpty()) {
            if (total.compareTo((BigDecimal) existing.get(0).get("total_cost")) != 0) {
                throw ApiException.conflict("COSTS_ALREADY_PUBLISHED", "Ride costs have already been published");
            }
            return;
        }
        var participants = participants(offer);
        int seats = participants.stream().mapToInt(p -> ((Number) p.get("seats")).intValue()).sum();
        long cents = total.movePointRight(2).longValueExact();
        long base = cents / seats;
        long remainder = cents % seats;
        UUID split = jdbc.queryForObject("""
                INSERT INTO fuel_splits(ride_offer_id, created_by_id, total_cost) VALUES (?, ?, ?) RETURNING id
                """, UUID.class, offer, user, total);
        for (var participant : participants) {
            int weight = ((Number) participant.get("seats")).intValue();
            long extra = Math.min(remainder, weight);
            BigDecimal amount = BigDecimal.valueOf(base * weight + extra, 2);
            remainder -= extra;
            jdbc.update("INSERT INTO fuel_shares(fuel_split_id, user_id, amount) VALUES (?, ?, ?)",
                    split, participant.get("id"), amount);
        }
    }

    // Every lifecycle mutation locks request -> offer -> booking, also matching request acceptance.
    private Map<String, Object> lockTrip(UUID user, UUID id) {
        var reference = first(jdbc.queryForList("SELECT b.ride_offer_id, b.ride_request_id "
                + TRIP_FROM + " AND b.id = ?", user, user, id));
        if (reference.get("ride_request_id") != null) {
            jdbc.queryForList("SELECT id FROM ride_requests WHERE id = ? FOR UPDATE", reference.get("ride_request_id"));
        }
        jdbc.queryForList("SELECT id FROM ride_offers WHERE id = ? FOR UPDATE", reference.get("ride_offer_id"));
        return first(jdbc.queryForList("""
                SELECT b.*, o.driver_id, o.status AS offer_status
                FROM bookings b JOIN ride_offers o ON o.id = b.ride_offer_id
                WHERE b.id = ? FOR UPDATE OF b
                """, id));
    }

    @Transactional
    public void transition(UUID user, UUID id, TripAction action) {
        var booking = lockTrip(user, id);
        boolean driver = user.equals(booking.get("driver_id"));
        if (action == TripAction.CANCEL) {
            cancelBooking(user, booking);
            return;
        }
        if (!driver) throw ApiException.forbidden("DRIVER_REQUIRED", "Only the driver can start or complete a ride");
        String offerStatus = (String) booking.get("offer_status");
        if (action == TripAction.COMPLETE && "COMPLETED".equals(booking.get("status"))) return;
        if (!"CONFIRMED".equals(booking.get("status"))) {
            throw ApiException.conflict("TRIP_CLOSED", "This reservation is closed");
        }
        UUID offer = (UUID) booking.get("ride_offer_id");
        if (action == TripAction.START) {
            if ("ONGOING".equals(offerStatus)) return;
            if (!List.of("OPEN", "FULL").contains(offerStatus)) {
                throw ApiException.conflict("INVALID_TRANSITION", "Ride cannot be started");
            }
            jdbc.update("UPDATE ride_offers SET status = 'ONGOING', started_at = now(), updated_at = now() WHERE id = ?", offer);
            jdbc.update("UPDATE bookings SET tracking_state = 'EN_ROUTE', tracking_updated_at = now(), updated_at = now() "
                    + "WHERE ride_offer_id = ? AND status = 'CONFIRMED'", offer);
            notifyPassengers(user, offer, "TRIP_STARTED");
        } else {
            if (!"ONGOING".equals(offerStatus)) {
                throw ApiException.conflict("INVALID_TRANSITION", "Start the ride before completing it");
            }
            jdbc.update("UPDATE ride_offers SET status = 'COMPLETED', completed_at = now(), updated_at = now() WHERE id = ?", offer);
            notifyPassengers(user, offer, "TRIP_COMPLETED");
            jdbc.update("""
                    UPDATE ride_requests SET status = 'COMPLETED', updated_at = now()
                    WHERE id IN (SELECT ride_request_id FROM bookings WHERE ride_offer_id = ? AND status = 'CONFIRMED')
                    """, offer);
            jdbc.update("""
                    UPDATE bookings SET status = 'COMPLETED', tracking_state = 'COMPLETED', tracking_updated_at = now(),
                        live_latitude = NULL, live_longitude = NULL, live_at = NULL, live_captured_at = NULL,
                        live_accuracy = NULL, live_heading = NULL, updated_at = now() WHERE ride_offer_id = ? AND status = 'CONFIRMED'
                    """, offer);
        }
    }

    private void notifyPassengers(UUID actor, UUID offer, String title) {
        jdbc.update("""
                INSERT INTO notifications (user_id, type, title, body, reference_type, reference_id)
                SELECT b.passenger_id, 'BOOKING', ?, u.full_name, 'BOOKING', b.id
                FROM bookings b JOIN users u ON u.id = ? WHERE b.ride_offer_id = ? AND b.status = 'CONFIRMED'
                """, title, actor, offer);
    }

    private void cancelBooking(UUID actor, Map<String, Object> booking) {
        if ("CANCELLED".equals(booking.get("status"))) return;
        if (!"CONFIRMED".equals(booking.get("status")) || "ONGOING".equals(booking.get("offer_status"))) {
            throw ApiException.conflict("INVALID_TRANSITION", "Only reservations before departure can be cancelled");
        }
        UUID id = (UUID) booking.get("id");
        UUID offer = (UUID) booking.get("ride_offer_id");
        UUID request = (UUID) booking.get("ride_request_id");
        if (request != null) {
            String requestStatus = actor.equals(booking.get("passenger_id")) ? "CANCELLED" : "PENDING";
            jdbc.update("UPDATE ride_requests SET status = ?, updated_at = now() WHERE id = ?", requestStatus, request);
            jdbc.update("UPDATE ride_offers SET status = 'CANCELLED', updated_at = now() WHERE id = ?", offer);
        } else {
            jdbc.update("""
                    UPDATE ride_offers SET available_seats = available_seats + ?, status = 'OPEN', updated_at = now()
                    WHERE id = ? AND status IN ('OPEN', 'FULL')
                    """, booking.get("seats_booked"), offer);
        }
        jdbc.update("""
                UPDATE bookings SET status = 'CANCELLED', tracking_state = 'CANCELLED', tracking_updated_at = now(),
                    cancelled_at = now(), updated_at = now(), live_latitude = NULL, live_longitude = NULL,
                    live_at = NULL, live_captured_at = NULL, live_accuracy = NULL, live_heading = NULL WHERE id = ?
                """, id);
        Object recipient = actor.equals(booking.get("driver_id")) ? booking.get("passenger_id") : booking.get("driver_id");
        jdbc.update("""
                INSERT INTO notifications (user_id, type, title, body, reference_type, reference_id)
                SELECT ?, 'BOOKING', 'TRIP_CANCELLED', full_name, 'BOOKING', ? FROM users WHERE id = ?
                """, recipient, id, actor);
    }

    @Transactional
    public void cancelListing(UUID user, Kind kind, UUID id) {
        lockOwnedListing(user, kind, id);
        if (kind == Kind.OFFER && Boolean.TRUE.equals(jdbc.queryForObject(
                "SELECT EXISTS (SELECT 1 FROM bookings WHERE ride_offer_id = ? AND ride_request_id IS NOT NULL)",
                Boolean.class, id))) {
            throw ApiException.conflict("USE_RESERVATION", "Manage a matched request through its reservation");
        }
        var listing = listing(user, kind, id);
        if ("CANCELLED".equals(listing.get("status"))) return;
        if (!Boolean.TRUE.equals(listing.get("can_cancel"))) {
            throw ApiException.conflict("INVALID_TRANSITION", "Listing can no longer be cancelled");
        }
        String relation = kind == Kind.OFFER ? "ride_offer_id" : "ride_request_id";
        var bookings = jdbc.queryForList("SELECT id FROM bookings WHERE " + relation
                + " = ? AND status = 'CONFIRMED' ORDER BY id", UUID.class, id);
        for (UUID bookingId : bookings) {
            var booking = lockTrip(user, bookingId);
            cancelBooking(user, booking);
        }
        jdbc.update("UPDATE " + table(kind) + " SET status = 'CANCELLED', updated_at = now() WHERE id = ?", id);
    }

    public List<Map<String, Object>> messages(UUID user, UUID id, long after) {
        trip(user, id);
        if (after <= 0) {
            return jdbc.queryForList("""
                    SELECT * FROM (SELECT id, body, sender_id = ? AS mine,
                        extract(epoch FROM created_at) * 1000 AS sent
                        FROM ride_messages WHERE booking_id = ? ORDER BY id DESC LIMIT 100) recent
                    ORDER BY id
                    """, user, id);
        }
        return jdbc.queryForList("""
                SELECT id, body, sender_id = ? AS mine, extract(epoch FROM created_at) * 1000 AS sent
                FROM ride_messages WHERE booking_id = ? AND id > ? ORDER BY id LIMIT 100
                """, user, id, after);
    }

    @Transactional
    public void send(UUID user, UUID id, String body) {
        var booking = lockTrip(user, id);
        if (!"CONFIRMED".equals(booking.get("status"))) {
            throw ApiException.conflict("TRIP_CLOSED", "Chat is read-only for a closed ride");
        }
        jdbc.update("INSERT INTO ride_messages (booking_id, sender_id, body) VALUES (?, ?, ?)",
                id, user, body.strip());
        var ride = trip(user, id);
        notify((UUID) ride.get(Boolean.TRUE.equals(ride.get("is_driver")) ? "passenger_id" : "driver_id"),
                id, "CHAT_MESSAGE", user);
    }

    @Transactional
    public void location(UUID user, UUID id, LiveLocation point) {
        var ride = lockTrip(user, id);
        if (!user.equals(ride.get("driver_id"))) {
            throw ApiException.forbidden("DRIVER_REQUIRED", "Only the driver can share a location");
        }
        if (point == null) {
            jdbc.update("UPDATE bookings SET live_latitude=NULL,live_longitude=NULL,live_at=NULL,live_captured_at=NULL,live_accuracy=NULL,live_heading=NULL WHERE ride_offer_id=?", ride.get("ride_offer_id"));
        } else {
            var now = Instant.now();
            var capturedAt = point.capturedAt() == null ? now : point.capturedAt();
            if (capturedAt.isBefore(now.minusSeconds(30)) || capturedAt.isAfter(now.plusSeconds(10)))
                throw ApiException.badRequest("LOCATION_STALE", "A recent GPS fix is required");
            if (!"CONFIRMED".equals(ride.get("status")) || java.util.Set.of("COMPLETED", "CANCELLED").contains(ride.get("tracking_state")))
                throw ApiException.conflict("TRIP_CLOSED", "Trip is no longer active");
            jdbc.update("""
                    UPDATE bookings SET live_latitude=?,live_longitude=?,live_at=now(),live_captured_at=?,live_accuracy=?,live_heading=?
                    WHERE ride_offer_id=? AND status='CONFIRMED' AND (live_captured_at IS NULL OR live_captured_at<=?)
                    """, point.latitude(), point.longitude(), java.sql.Timestamp.from(capturedAt), point.accuracy(), point.heading(),
                    ride.get("ride_offer_id"), java.sql.Timestamp.from(capturedAt));
        }
    }

    @Transactional
    public Map<String, Object> transition(UUID user, UUID id, TripState next) {
        var initial = trip(user, id);
        var locked = lockTrip(user, id);
        TripState current = TripState.valueOf((String) locked.get("tracking_state"));
        if (next == current) return trip(user, id);
        boolean driver = Boolean.TRUE.equals(initial.get("is_driver"));
        if (!driver && next != TripState.CANCELLED) throw ApiException.forbidden("DRIVER_REQUIRED", "Only the driver updates trip progress");
        boolean allowed = switch (current) {
            case CONFIRMED -> next == TripState.EN_ROUTE || next == TripState.CANCELLED;
            case EN_ROUTE -> next == TripState.ARRIVED || next == TripState.CANCELLED;
            case ARRIVED -> next == TripState.IN_PROGRESS || next == TripState.CANCELLED;
            case IN_PROGRESS -> next == TripState.COMPLETED;
            default -> false;
        };
        if (!allowed) throw ApiException.conflict("TRIP_STATE_INVALID", "Invalid trip transition");
        boolean terminal = next == TripState.COMPLETED || next == TripState.CANCELLED;
        jdbc.update("UPDATE bookings SET tracking_state=?,tracking_updated_at=now(),status=?,updated_at=now(),cancelled_at=CASE WHEN ? THEN now() ELSE cancelled_at END WHERE id=?",
                next.name(), terminal ? next.name() : "CONFIRMED", next == TripState.CANCELLED, id);
        if (terminal) jdbc.update("UPDATE bookings SET live_latitude=NULL,live_longitude=NULL,live_at=NULL,live_captured_at=NULL,live_accuracy=NULL,live_heading=NULL WHERE id=?", id);
        if (next == TripState.CANCELLED) {
            if (locked.get("ride_request_id") == null) {
                jdbc.update("UPDATE ride_offers SET available_seats=available_seats+?,status=CASE WHEN status='FULL' THEN 'OPEN' ELSE status END,updated_at=now() WHERE id=?",
                        locked.get("seats_booked"), locked.get("ride_offer_id"));
            } else {
                jdbc.update("UPDATE ride_offers SET status='CANCELLED' WHERE id=?", locked.get("ride_offer_id"));
                jdbc.update("UPDATE ride_requests SET status=?,updated_at=now() WHERE id=?",
                        driver ? "PENDING" : "CANCELLED", locked.get("ride_request_id"));
            }
        }
        if (next == TripState.COMPLETED && locked.get("ride_request_id") != null) {
            jdbc.update("UPDATE ride_requests SET status='COMPLETED',updated_at=now() WHERE id=?", locked.get("ride_request_id"));
        }
        UUID recipient = (UUID) initial.get(driver ? "passenger_id" : "driver_id");
        notify(recipient, id, "RIDE_" + next.name(), user);
        if (driver) {
            // A shared offer has one physical journey: keep its passengers in sync.
            var others = jdbc.queryForList("SELECT id FROM bookings WHERE ride_offer_id=? AND id<>? AND status='CONFIRMED' AND tracking_state<>?",
                    UUID.class, locked.get("ride_offer_id"), id, next.name());
            for (UUID other : others) transition(user, other, next);
            if (next == TripState.EN_ROUTE || next == TripState.COMPLETED || next == TripState.CANCELLED) {
                jdbc.update("""
                        UPDATE ride_offers SET status=?,updated_at=now(),
                            started_at=CASE WHEN ? THEN COALESCE(started_at,now()) ELSE started_at END,
                            completed_at=CASE WHEN ? THEN now() ELSE completed_at END WHERE id=?
                        """, next == TripState.EN_ROUTE ? "ONGOING" : next.name(),
                        next == TripState.EN_ROUTE, next == TripState.COMPLETED, locked.get("ride_offer_id"));
            }
        }
        return trip(user, id);
    }

    private void notify(UUID recipient, UUID booking, String title, UUID actor) {
        jdbc.update("""
                INSERT INTO notifications(user_id,type,title,body,reference_type,reference_id)
                SELECT ?,'RIDE_UPDATE',?,full_name,'BOOKING',? FROM users WHERE id=?
                """, recipient, title, booking, actor);
    }

    public List<Map<String, Object>> notifications(UUID user) {
        return jdbc.queryForList("""
                SELECT id, title, body, reference_id AS booking_id, read_at IS NOT NULL AS seen,
                    extract(epoch FROM created_at)*1000 AS created_at
                FROM notifications WHERE user_id = ? AND reference_type = 'BOOKING'
                    AND title IN ('REQUEST_ACCEPTED','OFFER_ACCEPTED','BOOKING_CONFIRMED','RIDE_EN_ROUTE','RIDE_ARRIVED',
                        'RIDE_IN_PROGRESS','RIDE_COMPLETED','RIDE_CANCELLED','RIDE_MESSAGE',
                        'TRIP_CANCELLED','TRIP_STARTED','TRIP_COMPLETED','CHAT_MESSAGE')
                ORDER BY created_at DESC LIMIT 100
                """, user);
    }

    public void read(UUID user, UUID id) {
        jdbc.update("UPDATE notifications SET read_at = now() WHERE user_id = ? AND id = ? AND read_at IS NULL", user, id);
    }

    private static Map<String, Object> first(List<Map<String, Object>> rows) {
        if (rows.isEmpty()) {
            throw ApiException.notFound("RIDE_NOT_FOUND", "Ride not found");
        }
        return rows.get(0);
    }

    private static String table(Kind kind) {
        return kind == Kind.OFFER ? "ride_offers" : "ride_requests";
    }

    private static String owner(Kind kind) {
        return kind == Kind.OFFER ? "driver_id" : "passenger_id";
    }

    private static String seats(Kind kind) {
        return kind == Kind.OFFER ? "available_seats" : "seats_needed";
    }

    private static String openStatus(Kind kind) {
        return kind == Kind.OFFER ? "OPEN" : "PENDING";
    }
}
