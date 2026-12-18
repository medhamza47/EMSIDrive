import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/data/dto/auth_requests.dart';
import '../../features/auth/presentation/email_verification_screen.dart';
import '../../features/auth/presentation/password_reset_screens.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/biometric_offer_host.dart';
import '../../features/auth/presentation/session_screen.dart';
import '../../features/auth/application/session_controller.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';

import '../../features/profile/presentation/profile_screen.dart';
import '../../features/vehicles/presentation/vehicles_screen.dart';
import '../../features/profile/presentation/profile_edit_screen.dart';
import '../../features/schedule/presentation/planning_screen.dart';
import '../../features/matching/presentation/suggestion_screens.dart';
import '../../features/rides/data/demo_drivers.dart';
import '../../features/rides/domain/marketplace_models.dart';
import '../../features/rides/presentation/accepted_ride_screen.dart';
import '../../features/rides/presentation/active_ride_bar.dart';
import '../../features/rides/presentation/trip_summary_screen.dart';
import '../../features/rides/presentation/marketplace_screens.dart';
import '../../features/rides/presentation/driver_screens.dart';
import '../../features/rides/presentation/ride_tracking_screen.dart';
import '../../features/rides/application/ride_mode_provider.dart';
import '../../features/rides/presentation/rides_screen.dart';
import '../../features/schedule/presentation/schedule_screens.dart';
import '../../features/schedule/domain/schedule_models.dart';
import '../../shared/widgets/app_bottom_nav_bar.dart';
import '../../shared/widgets/app_background.dart';
import 'routes.dart';

part 'app_router.g.dart';

/// Router instance exposed to the app.
///
/// Kept alive so the navigation state survives rebuilds of the widget tree.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = createAppRouter(
    initialLocation: AppRoutes.session,
    session: ref.watch(sessionControllerProvider),
  );
  ref.onDispose(router.dispose);
  return router;
}

/// Builds the [GoRouter] instance driving the app.
///
/// A [StatefulShellRoute.indexedStack] gives each of the four tabs its own
/// navigation stack while keeping the bottom bar permanently visible. The two
/// authentication routes live outside the shell so they render full screen.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.initial,
  SessionController? session,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: session == null
        ? null
        : (_, state) {
            final path = state.uri.path;
            final authenticating = AppRoutes.signedOutOnly.contains(path);
            switch (session.status) {
              case SessionStatus.restoring || SessionStatus.unavailable:
                if (path == AppRoutes.session) return null;
                return Uri(
                  path: AppRoutes.session,
                  queryParameters: authenticating
                      ? null
                      : {'from': state.uri.toString()},
                ).toString();
              case SessionStatus.signedOut:
                return authenticating ? null : AppRoutes.login;
              case SessionStatus.signedIn:
                if (path == AppRoutes.session) {
                  final destination = state.uri.queryParameters['from'];
                  final uri = destination == null
                      ? null
                      : Uri.tryParse(destination);
                  if (uri != null &&
                      !uri.hasScheme &&
                      !uri.hasAuthority &&
                      uri.path.startsWith('/') &&
                      uri.path != AppRoutes.session &&
                      !AppRoutes.signedOutOnly.contains(uri.path)) {
                    return uri.toString();
                  }
                  return AppRoutes.home;
                }
                return authenticating ? AppRoutes.home : null;
            }
          },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.session,
        builder: (_, _) => const SessionScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            _authTransitionPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) =>
            _authTransitionPage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        // The form only lives in memory: without it, start the registration again.
        redirect: (_, state) =>
            state.extra is RegisterRequestDto ? null : AppRoutes.register,
        pageBuilder: (_, state) => _authTransitionPage(
          state,
          EmailVerificationScreen(form: state.extra! as RegisterRequestDto),
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (_, state) => _authTransitionPage(
          state,
          ForgotPasswordScreen(
            initialEmail: state.uri.queryParameters['email'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        redirect: (_, state) =>
            (state.uri.queryParameters['email'] ?? '').isEmpty
            ? AppRoutes.forgotPassword
            : null,
        pageBuilder: (_, state) => _authTransitionPage(
          state,
          ResetPasswordScreen(email: state.uri.queryParameters['email']!),
        ),
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (_, state) => AcceptedRideScreen(
          id: state.pathParameters['id']!,
          openChat: state.uri.queryParameters['tab'] == 'chat',
        ),
        routes: [
          GoRoute(
            path: 'summary',
            builder: (_, state) =>
                TripSummaryScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/rides/schedule',
        redirect: (_, _) => AppRoutes.scheduleImport,
      ),
      GoRoute(
        path: '/rides/slots',
        redirect: (_, _) => AppRoutes.scheduleSlots,
      ),
      GoRoute(
        path: '/rides/suggestions',
        redirect: (_, _) => AppRoutes.suggestions,
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.rides,
                builder: (_, state) {
                  final query = state.uri.queryParameters;
                  // Older links: passenger=true, tab=offers|requests|mine.
                  final mode = switch (query['mode']) {
                    'driver' => RideMode.driver,
                    'passenger' => RideMode.passenger,
                    _ => query['passenger'] == 'true' ? RideMode.passenger : null,
                  };
                  final section = switch (query['section'] ?? query['tab']) {
                    'mine' || 'trips' => RideSection.trips,
                    'own' => RideSection.mine,
                    _ => RideSection.browse,
                  };
                  return RidesScreen(
                    key: ValueKey(state.uri.query),
                    initialMode: mode,
                    initialSection: section,
                    initialHistory: query['history'] == 'true',
                    openComposer: query['create'] == 'true',
                  );
                },
                routes: [
                  GoRoute(
                    path: 'listings/:kind/:id',
                    builder: (_, state) => ListingDetailScreen(
                      kind: state.pathParameters['kind'] == 'offer'
                          ? ListingKind.offer
                          : ListingKind.request,
                      id: state.pathParameters['id']!,
                    ),
                  ),
                  // Creation now happens in the Trajets bottom sheet.
                  GoRoute(
                    path: 'request',
                    redirect: (_, _) =>
                        '${AppRoutes.rides}?mode=passenger&create=true',
                  ),
                  GoRoute(
                    path: 'offer',
                    redirect: (_, _) =>
                        '${AppRoutes.rides}?mode=driver&create=true',
                  ),
                  GoRoute(
                    path: 'nearby',
                    builder: (_, _) => const NearbyDriversScreen(),
                  ),
                  GoRoute(
                    path: 'driver/:id',
                    builder: (_, state) => DriverDetailScreen(
                      driver: DemoDriver.find(state.pathParameters['id']),
                    ),
                  ),
                  GoRoute(
                    path: 'tracking',
                    builder: (_, _) =>
                        RideTrackingScreen(driver: DemoDriver.all.first),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (_, state) => RideTrackingScreen(
                          driver: DemoDriver.find(state.pathParameters['id']),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'fuel',
                    redirect: (_, _) => AppRoutes.rideHistory,
                  ),
                  GoRoute(
                    path: 'review',
                    redirect: (_, _) => AppRoutes.rideHistory,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.planning,
                builder: (_, _) => const PlanningScreen(),
                routes: [
                  GoRoute(
                    path: 'import',
                    builder: (_, _) => const ScheduleImportScreen(),
                  ),
                  GoRoute(
                    path: 'review',
                    builder: (_, state) => ScheduleSlotsScreen(
                      initial: state.extra is Timetable
                          ? state.extra as Timetable
                          : null,
                    ),
                  ),
                  GoRoute(
                    path: 'suggestions',
                    builder: (_, _) => const SuggestionsScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (_, state) => ListingDetailScreen(
                          kind: ListingKind.offer,
                          id: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: "edit",
                    builder: (_, _) => const ProfileEditScreen(),
                  ),
                  GoRoute(
                    path: 'vehicles',
                    builder: (_, _) => const VehiclesScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

CustomTransitionPage<void> _authTransitionPage(
  GoRouterState state,
  Widget child,
) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 240),
  reverseTransitionDuration: const Duration(milliseconds: 200),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    final eased = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(eased),
        child: child,
      ),
    );
  },
);

/// Shell hosting the four tab branches and the bottom navigation bar.
class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  /// Branch container maintained by the router.
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: AppBackground(
        showFullArtwork: navigationShell.currentIndex == AppTab.home.index,
        child: Theme(
          data: Theme.of(context)
              .copyWith(scaffoldBackgroundColor: Colors.transparent),
          child: BiometricOfferHost(child: navigationShell),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ActiveRideBar(),
          AppBottomNavBar(
            currentTab: AppTab.values[navigationShell.currentIndex],

            onTabSelected: (tab) => navigationShell.goBranch(
              tab.index,
              initialLocation: tab.index == navigationShell.currentIndex,
            ),
          ),
        ],
      ),
    );
  }
}
