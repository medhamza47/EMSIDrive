import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/notification_bell.dart';
import '../../../shared/widgets/skeleton_loader.dart';
import '../application/home_controller.dart';
import '../application/home_state.dart';
import '../domain/home_overview.dart';

const Color _homeGreen = Color(0xFF007A43);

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
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            children: switch (state) {
              HomeLoading() => _buildSkeleton(),
              HomeError(:final failure) => _buildError(ref, l10n, failure),
              HomeLoaded(:final overview) => _buildContent(context, overview),
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, HomeOverview overview) {
    return <Widget>[
      _GreetingHeader(name: overview.displayName),
      const SizedBox(height: 20),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: const Color(0xFF007A43),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Que souhaitez-vous faire ?',
                maxLines: 2,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF00552F),
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                ),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(left: 19, top: 4),
        child: Text(
          'Proposez un trajet ou recherchez une place en covoiturage.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: const Color(0xFF626773), height: 1.3),
        ),
      ),
      const SizedBox(height: 14),
      _QuickActionCard(
        eyebrow: 'Mode Conducteur',
        title: 'Proposer un trajet',
        subtitle: 'Proposez un trajet et prenez des passagers.',
        imagePath: AppAssets.homeDriverPhoto,
        imageAlignment: Alignment.centerRight,
        flipImage: true,
        icon: Icons.directions_car_rounded,
        onTap: () => context.go(AppRoutes.rideOffer),
      ),
      const SizedBox(height: 16),
      _QuickActionCard(
        eyebrow: 'Mode Passager',
        title: 'Trouver un trajet',
        subtitle: 'Trouvez un conducteur et r\u00e9servez une place.',
        imagePath: AppAssets.homePassengerPhoto,
        imageAlignment: Alignment.center,
        flipImage: true,
        icon: Icons.people_alt_rounded,
        onTap: () => context.go('${AppRoutes.rides}?tab=offers&passenger=true'),
      ),
      const SizedBox(height: 27),
      const _TrustCard(),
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
    SizedBox(height: 20),
    SkeletonLoader(height: 140, radius: 28),
    SizedBox(height: 16),
    SkeletonLoader(height: 140, radius: 28),
    SizedBox(height: 16),
    SkeletonLoader(height: 70, radius: 28),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFDDE2DE)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF14291D).withValues(alpha: .08),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const NotificationBell(),
            ),
            const SizedBox(width: 10),
            IconButton(
              tooltip: l10n.navProfile,
              onPressed: () => context.go(AppRoutes.profile),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              icon: Avatar(name: name, size: 32, showBorder: false),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.homeGreeting,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: const Color(0xFF626773)),
            ),
            Row(
              children: <Widget>[
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF111111),
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              'Content de te revoir sur EMSIDrive !',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: const Color(0xFF626773)),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.imageAlignment,
    this.flipImage = false,
    required this.icon,
    required this.onTap,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String imagePath;
  final Alignment imageAlignment;
  final bool flipImage;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: _homeGreen,
      elevation: 9,
      shadowColor: const Color(0xFF00552F).withValues(alpha: .25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: Colors.white.withValues(alpha: .72), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // A minimum height, not a fixed one: the card grows on narrow screens
        // and with larger system text instead of overflowing.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 140),
          child: Stack(
            fit: StackFit.passthrough,
            children: <Widget>[
              Positioned.fill(
                child: Transform.flip(
                  flipX: flipImage,
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    alignment: imageAlignment,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: _homeGreen),
                  ),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: <Color>[
                        Color(0xF200552F),
                        Color(0xE600552F),
                        Color(0x9900552F),
                        Color(0x0000552F),
                      ],
                      stops: <double>[0, .47, .7, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(17),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .38),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(icon, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                eyebrow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontSize: 20,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: .92),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: .16),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const SizedBox(
                            width: 38,
                            height: 38,
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: _homeGreen,
                              size: 25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustCard extends StatelessWidget {
  const _TrustCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 70),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFDCECE2)),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: <Color>[Colors.white, Color(0xFFDDF5E7)],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF00552F).withValues(alpha: .09),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 94,
            child: Image.asset(
              AppAssets.homeTrustPhoto,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          const Positioned(
            top: 0,
            bottom: 0,
            right: 56,
            width: 42,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[Color(0x00DDF5E7), Color(0xFFDDF5E7)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 81, 8),
            child: Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00552F),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: const Color(0xFF00552F).withValues(alpha: .18),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Ensemble, en toute confiance',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 12,
                          color: const Color(0xFF111111),
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Une communauté EMSI engagée pour un covoiturage plus responsable.',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF626773),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
