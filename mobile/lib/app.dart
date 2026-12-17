import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'features/notifications/presentation/push_host.dart';

/// Root widget of EMSIDrive.
///
/// Wires the EMSI theme, French localization and the router driven by Riverpod.
class EmsiDriveApp extends ConsumerWidget {
  const EmsiDriveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      builder: (_, child) => PushHost(child: child ?? const SizedBox.shrink()),
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      // The redesigned screens (white background, Marrakech artwork) are built
      // for the light theme only: in dark mode their text became unreadable.
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
