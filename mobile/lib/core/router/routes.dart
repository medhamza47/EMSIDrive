/// Route paths used by the app.
///
/// Centralizing them keeps `context.go('/...')` calls free of magic strings and
/// makes deep links easy to audit.
abstract final class AppRoutes {
  // Authentication (outside the bottom navigation shell).
  static const String login = '/login';
  static const String register = '/register';

  /// Registration code screen; needs the form as `extra`.
  static const String verifyEmail = '/register/verify';
  static const String session = '/session';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  /// Signed out screens: reachable without a session, left once signed in.
  static const Set<String> signedOutOnly = <String>{
    login,
    register,
    verifyEmail,
    forgotPassword,
    resetPassword,
  };

  /// Forgot password screen, with the login email prefilled when known.
  static String forgotPasswordFor(String email) => email.isEmpty
      ? forgotPassword
      : Uri(path: forgotPassword, queryParameters: {'email': email}).toString();

  /// Code entry screen for the reset requested for [email].
  static String resetPasswordFor(String email) =>
      Uri(path: resetPassword, queryParameters: {'email': email}).toString();

  // Shell (bottom navigation) destinations.
  static const String home = '/home';
  static const String rides = '/rides';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String profileEdit = '$profile/edit';
  static const String vehicles = '$profile/vehicles';
  static const String planning = '/planning';

  static const String rideRequest = '$rides/request';
  static const String rideOffer = '$rides/offer';
  static const String nearbyDrivers = '$rides/nearby';
  static const String rideTracking = '$rides/tracking';
  static const String fuelSplit = '$rides/fuel';
  static const String rideReview = '$rides/review';
  static const String rideHistory = '$rides?tab=mine&history=true';
  static const String scheduleImport = '$planning/import';
  static const String scheduleSlots = '$planning/review';
  static const String suggestions = '$planning/suggestions';

  static String driverDetail(String driverId) => '$rides/driver/$driverId';
  static String trackingFor(String driverId) => '$rideTracking/$driverId';
  static String suggestionDetail(String driverId) => '$suggestions/$driverId';
  static String listing(String kind, String id) => '$rides/listings/$kind/$id';
  static String acceptedRide(String id) => '/trip/$id';

  /// Same trip, opened directly on its Chat tab.
  static String tripChat(String id) => '/trip/$id?tab=chat';
  static String tripSummary(String id) => '/trip/$id/summary';

  /// Initial location shown when the app starts.
  ///
  /// Standalone router default. The application starts through [session].
  static const String initial = login;
}

/// The four top level sections reachable from the bottom navigation bar.
enum AppTab {
  home(path: AppRoutes.home),
  rides(path: AppRoutes.rides),
  planning(path: AppRoutes.planning),
  profile(path: AppRoutes.profile);

  const AppTab({required this.path});

  /// Absolute route path of the tab.
  final String path;

  /// Resolves the tab matching [location], falling back to [AppTab.home].
  static AppTab fromLocation(String location) {
    for (final tab in AppTab.values) {
      if (location == tab.path || location.startsWith('${tab.path}/')) {
        return tab;
      }
    }
    return AppTab.home;
  }
}
