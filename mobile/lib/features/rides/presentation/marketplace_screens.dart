import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/flow_page.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/marketplace_api.dart';
import '../domain/marketplace_models.dart';
import 'marketplace_map.dart';
import 'ride_summary_card.dart';
import '../application/active_rides_provider.dart';
import '../../notifications/data/ride_notices_provider.dart';
import 'trip_status.dart';
import 'ride_lifecycle.dart';
import 'ride_request_screen.dart';
import '../../home/application/home_controller.dart';
import '../../reports/presentation/report_screens.dart';

String rideDeparture(DateTime date) =>
    DateFormat.MMMEd('fr').add_Hm().format(date);

class MarketplaceBoard extends ConsumerStatefulWidget {
  const MarketplaceBoard({
    required this.initialTab,
    this.initialHistory = false,
    this.passengerMode = false,
    super.key,
  });

  final int initialTab;
  final bool initialHistory;
  final bool passengerMode;

  @override
  ConsumerState<MarketplaceBoard> createState() => _MarketplaceBoardState();
}

class _MarketplaceBoardState extends ConsumerState<MarketplaceBoard> {
  late int _tab = widget.initialTab;
  late Future<List<Object>> _items = _load();
  bool _mine = false;
  String? _acceptingListingId;
  late bool _history = widget.initialHistory;

  Future<List<Object>> _load() {
    final api = ref.read(marketplaceApiProvider);
    final future = Future<List<Object>>.sync(
      () => _tab == 2
          ? api.trips(history: _history)
          : api.listings(ListingKind.values[_tab], mine: _mine),
    );
    // Attach an error listener immediately, before the next frame subscribes
    // through FutureBuilder. FutureBuilder still receives the original error.
    future.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return future;
  }

  void _reload() => setState(() {
    _items = _load();
  });

  void _select(int tab) {
    setState(() {
      _tab = tab;
      _items = _load();
    });
  }

  @override
  void didUpdateWidget(covariant MarketplaceBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) _select(widget.initialTab);
  }

  Future<void> _open(String location) async {
    await context.push(location);
    if (mounted) _reload();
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
          icon: Icon(
            Icons.check_circle,
            size: 52,
            color: Theme.of(context).colorScheme.primary,
          ),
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
      if (mounted) context.pushReplacement(AppRoutes.acceptedRide(booking));
    } catch (_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.acceptRideError)));
      _reload();
    } finally {
      if (mounted) setState(() => _acceptingListingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final active =
        ref.watch(activeRidesProvider).asData?.value ?? <AcceptedRide>[];
    ref.listen(activeRidesProvider, (before, after) {
      String signature(List<AcceptedRide>? rides) =>
          rides?.map((r) => '${r.id}:${r.stage.name}').join(',') ?? '';
      if (after.hasValue &&
          signature(before?.asData?.value) != signature(after.asData?.value)) {
        _reload();
      }
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (!widget.passengerMode)
          SegmentedButton<int>(
            expandedInsets: EdgeInsets.zero,
            showSelectedIcon: false,
            segments: [
              for (final entry in [
                l.rideRequests,
                l.rideOffers,
                l.myAcceptedRides,
              ].asMap().entries)
                ButtonSegment(
                  value: entry.key,
                  label: Text(
                    entry.value,
                    key: ValueKey('rides-tab-${entry.key}'),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
            selected: {_tab},
            onSelectionChanged: (values) => _select(values.single),
          ),
        if (_tab < 2 && !widget.passengerMode)
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: Text(l.rideMyListings),
              selected: _mine,
              onSelected: (value) {
                _mine = value;
                _reload();
              },
            ),
          )
        else
          SegmentedButton<bool>(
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
        if (_tab < 2 && !widget.passengerMode)
          PrimaryButton(
            label: _tab == 0 ? l.requestTitle : l.offerTitle,
            icon: Icons.add,
            onPressed: () =>
                _open(_tab == 0 ? AppRoutes.rideRequest : AppRoutes.rideOffer),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            label: Text(l.refreshListings),
          ),
        ),
        FutureBuilder<List<Object>>(
          key: ValueKey(_tab),
          future: _items,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) {
              return Column(
                children: [
                  Text(l.marketplaceLoadError),
                  TextButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: Text(l.retryLabel),
                  ),
                ],
              );
            }
            final promoted = _tab == 2 || widget.passengerMode
                ? <AcceptedRide>[]
                : active
                      .where((r) => _tab == 1 || r.requestId != null)
                      .toList();
            final items = <Object>[
              ...promoted,
              ...(snapshot.data ?? []).where(
                (item) =>
                    item is! RideListing ||
                    !promoted.any(
                      (r) => _tab == 1
                          ? r.offerId == item.id
                          : r.requestId == item.id,
                    ),
              ),
            ];
            if (items.isEmpty) {
              return Text(switch (_tab) {
                0 => l.noRideRequests,
                1 => l.noRideOffers,
                _ => _history ? l.rideNoHistory : l.noAcceptedRides,
              });
            }

            return Column(
              spacing: 10,
              children: [
                for (final item in items)
                  switch (item) {
                    RideListing() => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RideSummaryCard(
                          path: item.path,
                          author: item.author,
                          seats: item.seats,
                          vehicleDetails: item.vehicleDetails,
                          showVehiclePhoto:
                              widget.passengerMode &&
                              item.kind == ListingKind.offer,
                          pricePerSeat: item.kind == ListingKind.offer
                              ? item.pricePerSeat
                              : null,
                          status: rideStatusLabel(l, item.status),
                          onTap: () =>
                              _open(AppRoutes.listing(item.kind.name, item.id)),
                        ),
                        if (widget.passengerMode) ...[
                          const SizedBox(height: 8),
                          PrimaryButton(
                            label: l.acceptRide,
                            isLoading: _acceptingListingId == item.id,
                            onPressed:
                                item.canAccept && _acceptingListingId == null
                                ? () => _acceptOffer(item)
                                : null,
                          ),
                        ],
                      ],
                    ),
                    AcceptedRide() => RideSummaryCard(
                      path: item.path,
                      author:
                          '${item.partner} · ${tripStageLabel(l, item.stage)}',
                      activeStatus: item.stage.active
                          ? tripStageLabel(l, item.stage)
                          : null,
                      status: rideStatusLabel(l, item.status),
                      onTap: () => _open(AppRoutes.acceptedRide(item.id)),
                    ),
                    _ => const SizedBox.shrink(),
                  },
              ],
            );
          },
        ),
      ],
    );
  }
}

class ListingDetailScreen extends ConsumerStatefulWidget {
  const ListingDetailScreen({required this.kind, required this.id, super.key});

  final ListingKind kind;
  final String id;

  @override
  ConsumerState<ListingDetailScreen> createState() =>
      _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen> {
  late Future<RideListing> _listing = _load();
  bool _accepting = false;

  Future<RideListing> _load() =>
      ref.read(marketplaceApiProvider).listing(widget.kind, widget.id);

  Future<void> _editListing(RideListing listing) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RideRequestScreen(
          isOffer: listing.kind == ListingKind.offer,
          editing: listing,
        ),
      ),
    );
    if (!mounted) return;
    final listingFuture = _load();
    setState(() {
      _listing = listingFuture;
    });
  }

  Future<void> _cancelListing(RideListing listing) async {
    final l = AppLocalizations.of(context);
    if (!await confirmRideAction(context, l.rideCancelListingHint) ||
        !mounted) {
      return;
    }
    setState(() => _accepting = true);
    try {
      await ref.read(marketplaceApiProvider).cancelListing(listing);
      ref.invalidate(homeControllerProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.rideActionFailed)));
      }
    } finally {
      if (mounted) {
        final listingFuture = _load();
        setState(() {
          _accepting = false;
          _listing = listingFuture;
        });
      }
    }
  }

  Future<void> _accept(RideListing listing) async {
    setState(() => _accepting = true);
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
          icon: Icon(
            Icons.check_circle,
            size: 52,
            color: Theme.of(context).colorScheme.primary,
          ),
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
      if (mounted) context.pushReplacement(AppRoutes.acceptedRide(booking));
    } catch (_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.acceptRideError)));
      final refreshedListing = _load();
      setState(() {
        _listing = refreshedListing;
      });
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<RideListing>(
      future: _listing,
      builder: (context, snapshot) {
        final listing = snapshot.data;
        return FlowPage(
          title: widget.kind == ListingKind.request
              ? l.rideRequestDetail
              : l.rideOfferDetail,
          children: [
            if (snapshot.hasError)
              Text(l.marketplaceLoadError)
            else if (listing == null)
              const LinearProgressIndicator()
            else ...[
              Text(rideStatusLabel(l, listing.status)),
              AppCard(
                leading: Avatar(name: listing.author),
                child: FlowCopy(listing.author, l.seatsValue(listing.seats)),
              ),
              FlowCopy(
                listing.path.title,
                rideDeparture(listing.path.departure),
              ),
              if (listing.vehicleDetails != null)
                Text(listing.vehicleDetails!.label),
              if (listing.pricePerSeat != null)
                Text(
                  'Prix proposé : ${listing.pricePerSeat!.toStringAsFixed(2)} DH / place',
                ),
              if (listing.authorRating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l.tripRatingLabel(
                        listing.authorRating!.toStringAsFixed(1),
                        listing.authorRatingCount,
                      ),
                    ),
                  ],
                ),
              if (listing.notes case final notes? when notes.isNotEmpty)
                Text(notes),
              if (!listing.own) Text(l.approximatePickup),
              MarketplaceMap(path: listing.path, previewOnOpen: true),
              if (listing.canAccept)
                PrimaryButton(
                  label: l.acceptRide,
                  isLoading: _accepting,
                  onPressed: () => _accept(listing),
                )
              else
                Text(listing.own ? l.ownRideListing : l.rideUnavailable),
              if (listing.own && listing.canEdit)
                OutlinedButton.icon(
                  onPressed: _accepting ? null : () => _editListing(listing),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l.rideEditListing),
                ),
              if (listing.own && !listing.canEdit && listing.canCancel)
                Text(l.rideEditLocked),
              if (listing.own && listing.canCancel)
                OutlinedButton.icon(
                  onPressed: _accepting ? null : () => _cancelListing(listing),
                  icon: const Icon(Icons.cancel_outlined),
                  label: Text(l.rideCancelListing),
                ),
              if (!listing.own)
                OutlinedButton.icon(
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l.reportTitle),
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => ReportScreen(
                        contextData: {
                          'kind': listing.kind.name.toUpperCase(),
                          'listingId': listing.id,
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
