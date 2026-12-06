import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/brand_palette.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/notification_bell.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../shared/widgets/skeleton_loader.dart';
import '../application/home_controller.dart';
import '../application/home_state.dart';
import '../domain/home_overview.dart';
import '../domain/upcoming_trip.dart';

const Color _homeGreen = BrandPalette.green;
const double _cardRadius = 22;

/// Accueil tab with the student's next trips and the main ride actions.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) =>
      ref.read(homeControllerProvider.notifier).refresh();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(homeControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          color: _homeGreen,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: switch (state) {
              HomeLoading() => _buildSkeleton(),
              HomeError(:final failure) => _buildError(ref, l10n, failure),
              HomeLoaded(:final overview) => _buildContent(
                context,
                l10n,
                overview,
              ),
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    HomeOverview overview,
  ) {
    return <Widget>[
      _GreetingHeader(name: overview.displayName),
      const SizedBox(height: 20),
      _MainRideCard(
        title: l10n.homeHeroTitle,
        subtitle: l10n.homeSearchRideSubtitle,
        buttonLabel: l10n.homeSearchRideTitle,
        onPressed: () => context.go('${AppRoutes.rides}?tab=offers'),
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, constraints) {
          final offer = _QuickActionCard(
            title: l10n.homeOfferRideTitle,
            subtitle: l10n.homeOfferRideSubtitle,
            icon: Icons.directions_car_outlined,
            onTap: () => context.go(AppRoutes.rideOffer),
          );
          final planning = _QuickActionCard(
            title: l10n.homePlanTitle,
            subtitle: l10n.homePlanSubtitle,
            icon: Icons.calendar_month_outlined,
            onTap: () => context.go(AppRoutes.planning),
          );

          if (constraints.maxWidth < 330 ||
              MediaQuery.textScalerOf(context).scale(16) > 20) {
            return Column(
              children: <Widget>[offer, const SizedBox(height: 12), planning],
            );
          }

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: offer),
                const SizedBox(width: 12),
                Expanded(child: planning),
              ],
            ),
          );
        },
      ),
      const SizedBox(height: 24),
      SectionTitle(
        title: l10n.homeUpcomingTripsTitle,
        action: l10n.homeSeeAll,
        onActionPressed: () => context.go('${AppRoutes.rides}?tab=mine'),
      ),
      const SizedBox(height: 8),
      if (overview.hasNoUpcomingTrips)
        _EmptyTripsMessage(
          title: l10n.homeNoUpcomingTripsTitle,
          subtitle: l10n.homeNoUpcomingTripsMessage,
        )
      else
        ...overview.upcomingTrips.map(
          (trip) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _UpcomingTripRow(trip: trip, l10n: l10n),
          ),
        ),
      const SizedBox(height: 4),
    ];
  }

  List<Widget> _buildError(
    WidgetRef ref,
    AppLocalizations l10n,
    AppFailure failure,
  ) => <Widget>[
    const SizedBox(height: 100),
    ErrorState(
      title: l10n.homeErrorTitle,
      message: _failureMessage(l10n, failure),
      retryLabel: l10n.retryLabel,
      onRetry: () => ref.read(homeControllerProvider.notifier).reload(),
    ),
  ];

  List<Widget> _buildSkeleton() => <Widget>[
    const SizedBox(height: 18),
    const Row(
      children: <Widget>[
        SkeletonLoader(width: 42, height: 42, radius: 24),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SkeletonLoader.line(width: 64),
              SizedBox(height: 6),
              SkeletonLoader(width: 108, height: 16, radius: 4),
            ],
          ),
        ),
        SkeletonLoader(width: 40, height: 40, radius: 22),
      ],
    ),
    SizedBox(height: 20),
    SkeletonLoader(height: 176, radius: _cardRadius),
    SizedBox(height: 16),
    Row(
      children: <Widget>[
        Expanded(child: SkeletonLoader(height: 132, radius: _cardRadius)),
        SizedBox(width: 12),
        Expanded(child: SkeletonLoader(height: 132, radius: _cardRadius)),
      ],
    ),
    SizedBox(height: 24),
    SkeletonLoader.line(width: 150),
    SizedBox(height: 12),
    SkeletonLoader(height: 76, radius: _cardRadius),
  ];

  String _failureMessage(AppLocalizations l10n, AppFailure failure) {
    return switch (failure) {
      NetworkFailure() => l10n.networkErrorMessage,
      TimeoutFailure() => l10n.timeoutErrorMessage,
      _ => l10n.genericErrorMessage,
    };
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.homeGreeting,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF111111),
                ),
              ),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF111111),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.navProfile,
          onPressed: () => context.go(AppRoutes.profile),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          icon: Avatar(name: name, size: 40, showBorder: false),
        ),
        const NotificationBell(),
      ],
    );
  }
}

class _MainRideCard extends StatelessWidget {
  const _MainRideCard({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[BrandPalette.green, Color(0xFF004A26)],
        ),
        borderRadius: BorderRadius.circular(_cardRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: BrandPalette.green.withValues(alpha: .16),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.route_rounded, color: Colors.white, size: 30),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _homeGreen,
              minimumSize: const Size.fromHeight(52),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.search_rounded),
            label: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: BrandPalette.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
        side: const BorderSide(color: Color(0xFFDCE5DF)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(icon, color: _homeGreen, size: 27),
                  const Spacer(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F2E9),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(7),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: _homeGreen,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF111111),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF111111),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTripsMessage extends StatelessWidget {
  const _EmptyTripsMessage({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: BrandPalette.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFDCE5DF)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        child: Row(
          children: <Widget>[
            const Icon(Icons.alt_route_rounded, color: _homeGreen, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF111111),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF111111),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingTripRow extends StatelessWidget {
  const _UpcomingTripRow({required this.trip, required this.l10n});

  final UpcomingTrip trip;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = trip.status == TripStatus.ongoing
        ? '${l10n.rideStatusOngoing} · ${trip.timeLabel}'
        : trip.driverName == null
        ? l10n.homeTripPending(trip.timeLabel)
        : l10n.homeTripWithDriver(trip.timeLabel, trip.driverName!);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8E3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.acceptedRide(trip.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.directions_car_outlined,
                color: _homeGreen,
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.homeTripRoute(trip.origin, trip.destination),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: const Color(0xFF111111),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (trip.status != TripStatus.ongoing) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE4F2E9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              trip.status == TripStatus.confirmed
                                  ? l10n.tripStatusConfirmed
                                  : l10n.tripStatusPending,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: _homeGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF111111),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Color(0xFF111111)),
            ],
          ),
        ),
      ),
    );
  }
}
