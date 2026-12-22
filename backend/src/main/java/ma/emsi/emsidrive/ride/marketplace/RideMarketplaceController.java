package ma.emsi.emsidrive.ride.marketplace;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import ma.emsi.emsidrive.auth.security.AuthenticatedUser;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/marketplace")
public class RideMarketplaceController {
    private final RideMarketplace service;

    public RideMarketplaceController(RideMarketplace service) {
        this.service = service;
    }

    public enum Kind { REQUEST, OFFER }
    public enum Campus { CENTRE, TARGA }
    public enum Vehicle { MOTO, CAR, ANY }
    public enum TripAction { START, COMPLETE, CANCEL }

    public record ListingInput(
            @NotNull Kind kind, @NotNull Campus campus, @NotNull Boolean toCampus,
            @NotNull @Valid Point point, @NotNull @Future OffsetDateTime departure,
            @Min(1) @Max(4) int seats, @NotNull Vehicle vehicle, @Size(max = 500) String notes,
            UUID vehicleId,
            @DecimalMin("0.01") @DecimalMax("99999999.99")
            @Digits(integer = 8, fraction = 2) java.math.BigDecimal pricePerSeat) {}

    public record ReviewInput(@Min(1) @Max(5) int score, @Size(max = 500) String comment) {}
    public record CostInput(@NotNull @DecimalMin("0.00") @DecimalMax("99999.99")
                            @Digits(integer = 5, fraction = 2) java.math.BigDecimal total) {}

    @GetMapping("/trips/{id}/summary")
    public Map<String, Object> summary(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id) {
        return service.summary(user.id(), id);
    }

    @PutMapping("/trips/{id}/review")
    public void review(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id,
                       @Valid @RequestBody ReviewInput input) {
        service.review(user.id(), id, input);
    }

    @PutMapping("/trips/{id}/costs")
    public void costs(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id,
                      @Valid @RequestBody CostInput input) {
        service.costs(user.id(), id, input.total());
    }

    public record Point(
            @NotNull @DecimalMin("-90") @DecimalMax("90") java.math.BigDecimal latitude,
            @NotNull @DecimalMin("-180") @DecimalMax("180") java.math.BigDecimal longitude) {}

    public record MessageInput(@NotBlank @Size(max = 1000) String body) {}
    public enum TripState { CONFIRMED, EN_ROUTE, ARRIVED, IN_PROGRESS, COMPLETED, CANCELLED }
    public record StateInput(@NotNull TripState state) {}
    public record LiveLocation(
            @NotNull @DecimalMin("-90") @DecimalMax("90") java.math.BigDecimal latitude,
            @NotNull @DecimalMin("-180") @DecimalMax("180") java.math.BigDecimal longitude,
            java.time.Instant capturedAt,
            @DecimalMin("0") @DecimalMax("150") Double accuracy,
            @DecimalMin("0") @DecimalMax("360") Double heading) {}
    public record ListingUpdate(@NotNull @Valid ListingInput listing, @NotBlank String revision) {}

    @GetMapping("/listings")
    public List<Map<String, Object>> listings(
            @AuthenticationPrincipal AuthenticatedUser user, @RequestParam Kind kind,
            @RequestParam(defaultValue = "false") boolean mine) {
        return service.listings(user.id(), kind, mine);
    }

    @PostMapping("/listings")
    public Map<String, UUID> publish(
            @AuthenticationPrincipal AuthenticatedUser user, @Valid @RequestBody ListingInput input) {
        return Map.of("id", service.publish(user.id(), input));
    }

    @GetMapping("/listings/{kind}/{id}")
    public Map<String, Object> listing(@AuthenticationPrincipal AuthenticatedUser user,
            @PathVariable Kind kind, @PathVariable UUID id) {
        return service.listing(user.id(), kind, id);
    }

    @PostMapping("/listings/{kind}/{id}/accept")
    public Map<String, UUID> accept(@AuthenticationPrincipal AuthenticatedUser user,
            @PathVariable Kind kind, @PathVariable UUID id) {
        return Map.of("id", service.accept(user.id(), kind, id));
    }

    @PutMapping("/listings/{kind}/{id}")
    public void updateListing(@AuthenticationPrincipal AuthenticatedUser user,
            @PathVariable Kind kind, @PathVariable UUID id, @Valid @RequestBody ListingUpdate input) {
        service.updateListing(user.id(), kind, id, input);
    }

    @PostMapping("/listings/{kind}/{id}/cancel")
    public void cancelListing(@AuthenticationPrincipal AuthenticatedUser user,
            @PathVariable Kind kind, @PathVariable UUID id) {
        service.cancelListing(user.id(), kind, id);
    }

    @GetMapping("/trips")
    public List<Map<String, Object>> trips(@AuthenticationPrincipal AuthenticatedUser user,
            @RequestParam(defaultValue = "false") boolean history) {
        return service.trips(user.id(), history);
    }

    @PostMapping("/trips/{id}/actions/{action}")
    public void transition(@AuthenticationPrincipal AuthenticatedUser user,
            @PathVariable UUID id, @PathVariable TripAction action) {
        service.transition(user.id(), id, action);
    }

    @GetMapping("/trips/{id}")
    public Map<String, Object> trip(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id) {
        return service.trip(user.id(), id);
    }

    @GetMapping("/trips/{id}/messages")
    public List<Map<String, Object>> messages(@AuthenticationPrincipal AuthenticatedUser user,
            @PathVariable UUID id, @RequestParam(defaultValue = "0") long after) {
        return service.messages(user.id(), id, after);
    }

    @PostMapping("/trips/{id}/messages")
    public void message(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id,
            @Valid @RequestBody MessageInput message) {
        service.send(user.id(), id, message.body());
    }

    @PutMapping("/trips/{id}/location")
    public void location(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id,
            @Valid @RequestBody LiveLocation point) {
        service.location(user.id(), id, point);
    }

    @PutMapping("/trips/{id}/state")
    public Map<String, Object> state(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id,
            @Valid @RequestBody StateInput input) {
        return service.transition(user.id(), id, input.state());
    }

    @DeleteMapping("/trips/{id}/location")
    public void stopLocation(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id) {
        service.location(user.id(), id, null);
    }

    @GetMapping("/notifications")
    public List<Map<String, Object>> notifications(@AuthenticationPrincipal AuthenticatedUser user) {
        return service.notifications(user.id());
    }

    @PutMapping("/notifications/{id}/read")
    public void read(@AuthenticationPrincipal AuthenticatedUser user, @PathVariable UUID id) {
        service.read(user.id(), id);
    }
}
