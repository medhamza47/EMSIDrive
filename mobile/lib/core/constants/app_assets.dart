import 'dart:ui' show Brightness;

/// Asset paths bundled with the application.
///
/// Centralized so a renamed file only breaks one line and widgets never embed
/// string literals.
abstract final class AppAssets {
  /// Marrakech illustration used behind the login form.
  static const String loginBackground =
      'assets/images/Fond minimaliste marocain avec route courbe.png';

  /// EMSIDrive wordmark on a transparent background, for the light theme.
  static const String logo = 'assets/images/logo.png';

  /// Same wordmark for the dark theme: white text and a brighter green so it
  /// stays readable on dark surfaces.
  static const String logoDark = 'assets/images/logo_dark.png';

  /// Photo backgrounds and role illustrations used on the home screen.
  static const String homeDriverPhoto = 'assets/images/home_driver_road.jpg';
  static const String homePassengerPhoto = 'assets/images/home_passenger.jpg';
  static const String homeTrustPhoto = 'assets/images/home_trust.jpg';

  /// Wordmark matching the theme [brightness].
  static String logoFor(Brightness brightness) =>
      brightness == Brightness.dark ? logoDark : logo;
}
