import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/notification_bell.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../notifications/data/ride_notices_provider.dart';
import '../../vehicles/data/vehicles_repository.dart';
import '../application/active_rides_provider.dart';
import '../application/ride_mode_provider.dart';
import '../data/marketplace_api.dart';
import '../domain/marketplace_models.dart';
import 'ride_composer_sheet.dart';
import 'ride_lifecycle.dart';
import 'ride_mode_switch.dart';
import 'ride_summary_card.dart';
import 'trip_status.dart';

/// What the Trajets tab shows below the mode switch.
enum RideSection {
  /// Passenger: drivers' offers. Driver: passengers' requests.
  browse,

  /// Passenger: own requests. Driver: own offers.
  mine,

  /// Accepted trips, active or past.
  trips,
}

/// Trajets tab organised around the student's current mode: a passenger
/// browses offers and posts requests, a driver browses requests and posts
/// offers. Creating either opens a short bottom sheet.
class RidesScreen extends ConsumerStatefulWidget {
  const RidesScreen({
    this.initialSection = RideSection.browse,
    this.initialHistory = false,
    this.initialMode,
    this.openComposer = false,
    super.key,
  });

  final RideSection initialSection;
  final bool initialHistory;

  /// Mode requested by the link that opened the tab, if any.
  final RideMode? initialMode;

  /// Opens the creation sheet as soon as the tab is shown.
  final bool openComposer;

  @override
  ConsumerState<RidesScreen> createState() => _RidesScreenState();
}

class _RidesScreenState extends ConsumerState<RidesScreen> {
  late RideSection _section = widget.initialSection;
  late bool _history = widget.initialHistory;
  late Future<List<Object>> _items = _load();
  String? _acceptingListingId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final mode = widget.initialMode;
      if (mode != null && ref.read(rideModeProvider) != mode) {
        await ref.read(rideModeProvider.notifier).choose(mode);
      }
      if (mounted && widget.openComposer) _compose();
    });
  }

  RideMode get _mode => ref.read(rideModeProvider);

  Future<List<Object>> _load() {
    final api = ref.read(marketplaceApiProvider);
    final passenger = _mode == RideMode.passenger;
    final future = Future<List<Object>>.sync(() => switch (_section) {
      // Browsing shows other students only: one's own listings live in "mine".
      RideSection.browse => api
          .listings(passenger ? ListingKind.offer : ListingKind.request)
          .then((all) => all.where((listing) => !listing.own).toList()),
      RideSection.mine => api.listings(
        passenger ? ListingKind.request : ListingKind.offer,
        mine: true,
      ),
      RideSection.trips => api.trips(history: _history),
    });
    // FutureBuilder subscribes on the next frame; keep the error observed.
    future.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return future;
  }

  void _reload() => setState(() {
    _items = _load();
  });

  Future<void> _refresh() async {
    _reload();
    try {
      await _items;
    } catch (_) {
      /* The error is shown in the list. */
    }
  }

  void _select(RideSection section) {
    if (section == _section) return;
    setState(() {
      _section = section;
      _items = _load();
    });
  }

  Future<void> _open(String location) async {
    await context.push(location);
    if (mounted) _reload();
  }

  Future<void> _compose() async {
    final driver = _mode == RideMode.driver;
    final published = await showRideComposer(context, isOffer: driver);
    if (!mounted || !published) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(driver ? l.composerPublishedOffer : l.composerPublishedRequest)),
    );
    setState(() {
      _section = RideSection.mine;
      _items = _load();
    });
  }

  Future<void> _acceptOffer(RideListing listing) async {
    setState(() => _acceptingListingId = listing.id);
    try {
      final booking = await ref.read(marketplaceApiProvider).accept(listing);
      ref.invalidate(activeRidesProvider);
      ref.invalidate(rideNoticesProvider);
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(Icons.check_circle, size: 52, color: Theme.of(context).colorScheme.primary),
          title: Text(l.tripBookingConfirmed),
          content: Text(listing.author),
          actions: [
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.near_me_outlined),
              label: Text(l.tripFollow),
            ),
          ],
        ),
      );
      if (mounted) context.push(AppRoutes.acceptedRide(booking));
    } catch (_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.acceptRideError)));
      _reload();
    } finally {
      if (mounted) setState(() => _acceptingListingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mode = ref.watch(rideModeProvider);
    final driver = mode == RideMode.driver;
    ref.listen(rideModeProvider, (before, after) {
      if (before != after) _reload();
    });
    ref.listen(activeRidesProvider, (before, after) {
      String signature(List<AcceptedRide>? rides) =>
          rides?.map((r) => '${r.id}:${r.stage.name}').join(',') ?? '';
      if (after.hasValue && signature(before?.asData?.value) != signature(after.asData?.value)) {
        _reload();
      }
    });
    final vehicles = driver ? ref.watch(vehiclesProvider) : null;
    final needsVehicle = vehicles != null && vehicles.hasValue && vehicles.value!.isEmpty;

    final sections = <RideSection, String>{
      RideSection.browse: driver ? l.rideSectionPassengers : l.rideSectionOffersForPassenger,
      RideSection.mine: driver ? l.rideSectionMyOffers : l.rideSectionMyRequests,
      RideSection.trips: l.myAcceptedRides,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l.navRides),
        actions: const [NotificationBell(), SizedBox(width: 8)],
      ),
      // The shell's floating navigation bar (and active ride bar) is drawn over
      // this page: lift the button above them.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
          child: FloatingActionButton.extended(
            key: ValueKey('ride-fab-${mode.name}'),
            heroTag: null,
            onPressed: needsVehicle ? () => _open(AppRoutes.vehicles) : _compose,
            icon: Icon(driver ? Icons.add_road_rounded : Icons.search_rounded),
            label: Text(driver ? l.rideFabOffer : l.rideFabRequest),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          // Room for the floating button above the navigation bar.
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.paddingOf(context).bottom + 96),
          children: [
            RideModeSwitch(
              mode: mode,
              onChanged: (value) => ref.read(rideModeProvider.notifier).choose(value),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: needsVehicle
                  ? Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              Row(
                                spacing: 12,
                                children: [
                                  Icon(
                                    Icons.directions_car_filled_outlined,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                  Expanded(child: Text(l.rideDriverNeedsVehicle)),
                                ],
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton.tonalIcon(
                                  onPressed: () => _open(AppRoutes.vehicles),
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(l.rideAddVehicle),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final entry in sections.entries)
                    ChoiceChip(
                      key: ValueKey('ride-section-${entry.key.name}'),
                      label: Text(entry.value),
                      selected: _section == entry.key,
                      showCheckmark: false,
                      onSelected: (_) => _select(entry.key),
                    ),
                ],
              ),
            ),
            if (_section == RideSection.trips) ...[
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, label: Text(l.rideActiveTrips)),
                  ButtonSegment(value: true, label: Text(l.rideHistory)),
                ],
                selected: {_history},
                onSelectionChanged: (value) {
                  _history = value.single;
                  _reload();
                },
              ),
            ],
            const SizedBox(height: 16),
            FutureBuilder<List<Object>>(
              future: _items,
              builder: (context, snapshot) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOut,
                child: KeyedSubtree(
                  key: ValueKey(
                    '${mode.name}-${_section.name}-$_history-${snapshot.connectionState.name}-${snapshot.hasError}',
                  ),
                  child: _list(context, snapshot, mode),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, AsyncSnapshot<List<Object>> snapshot, RideMode mode) {
    final l = AppLocalizations.of(context);
    final passenger = mode == RideMode.passenger;
    if (snapshot.connectionState != ConnectionState.done) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (snapshot.hasError) {
      return _EmptyState(
        icon: Icons.cloud_off_rounded,
        message: l.marketplaceLoadError,
        action: TextButton.icon(
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
          label: Text(l.retryLabel),
        ),
      );
    }
    final items = snapshot.data ?? const <Object>[];
    if (items.isEmpty) {
      return _EmptyState(
        icon: switch (_section) {
          RideSection.browse => passenger ? Icons.directions_car_outlined : Icons.hail_rounded,
          RideSection.mine => Icons.inbox_outlined,
          RideSection.trips => Icons.route_outlined,
        },
        message: switch (_section) {
          RideSection.browse => passenger ? l.rideEmptyOffersForPassenger : l.rideEmptyPassengers,
          RideSection.mine => passenger ? l.rideEmptyMyRequests : l.rideEmptyMyOffers,
          RideSection.trips => _history ? l.rideNoHistory : l.noAcceptedRides,
        },
      );
    }
    final bookable = passenger && _section == RideSection.browse;
    return Column(
      spacing: 12,
      children: [
        for (final (index, item) in items.indexed)
          _Appear(
            delay: Duration(milliseconds: 40 * index.clamp(0, 8)),
            child: switch (item) {
              RideListing() => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  RideSummaryCard(
                    path: item.path,
                    author: item.author,
                    seats: item.seats,
                    vehicleDetails: item.vehicleDetails,
                    showVehiclePhoto: item.kind == ListingKind.offer,
                    pricePerSeat: item.kind == ListingKind.offer ? item.pricePerSeat : null,
                    status: rideStatusLabel(l, item.status),
                    onTap: () => _open(AppRoutes.listing(item.kind.name, item.id)),
                  ),
                  if (bookable)
                    PrimaryButton(
                      label: l.acceptRide,
                      expanded: true,
                      isLoading: _acceptingListingId == item.id,
                      onPressed: item.canAccept && _acceptingListingId == null
                          ? () => _acceptOffer(item)
                          : null,
                    ),
                ],
              ),
              AcceptedRide() => RideSummaryCard(
                path: item.path,
                author: '${item.partner} · ${tripStageLabel(l, item.stage)}',
                activeStatus: item.stage.active ? tripStageLabel(l, item.stage) : null,
                status: rideStatusLabel(l, item.status),
                onTap: () => _open(AppRoutes.acceptedRide(item.id)),
              ),
              _ => const SizedBox.shrink(),
            },
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 12),
      child: Column(
        spacing: 12,
        children: [
          Icon(icon, size: 48, color: theme.colorScheme.primary.withValues(alpha: .6)),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Fades and lifts a list item in, slightly after the previous one.
class _Appear extends StatefulWidget {
  const _Appear({required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> with SingleTickerProviderStateMixin {
  static const _length = Duration(milliseconds: 320);

  // The delay is part of the animation, so no timer outlives the widget.
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.delay + _length,
  )..forward();
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMilliseconds / (widget.delay + _length).inMilliseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(
      position: Tween(begin: const Offset(0, .06), end: Offset.zero).animate(_curve),
      child: widget.child,
    ),
  );
}
