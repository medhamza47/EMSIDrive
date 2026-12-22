import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/brand_palette.dart';

/// Shared branded shell for every authentication route.
class AuthPageFrame extends StatelessWidget {
  const AuthPageFrame({
    required this.child,
    this.showBackButton = false,
    this.onBack,
    this.isBusy = false,
    super.key,
  });

  final Widget child;
  final bool showBackButton;
  final VoidCallback? onBack;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    final authScheme = baseTheme.colorScheme.copyWith(
      primary: BrandPalette.green,
      onPrimary: BrandPalette.white,
      onSurface: BrandPalette.black,
      onSurfaceVariant: BrandPalette.black,
      surface: BrandPalette.white,
      surfaceContainerLow: BrandPalette.white,
      outlineVariant: BrandPalette.black.withValues(alpha: 0.16),
    );
    final authTheme = baseTheme.copyWith(
      colorScheme: authScheme,
      textTheme: baseTheme.textTheme.apply(
        bodyColor: BrandPalette.black,
        displayColor: BrandPalette.black,
      ),
      scaffoldBackgroundColor: Colors.transparent,
      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: BrandPalette.white.withValues(alpha: 0.94),
        border: OutlineInputBorder(
          borderRadius: AppRadius.controlShape,
          borderSide: BorderSide(color: authScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlShape,
          borderSide: BorderSide(color: authScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlShape,
          borderSide: const BorderSide(color: BrandPalette.green, width: 2),
        ),
      ),
    );

    return Theme(
      data: authTheme,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(AppAssets.loginBackground, fit: BoxFit.cover),
            SafeArea(
              child: Column(
                children: <Widget>[
                  if (showBackButton)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: isBusy
                            ? null
                            : onBack ??
                                  () {
                                    if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go(AppRoutes.login);
                                    }
                                  },
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        icon: const Icon(Icons.arrow_back),
                        color: BrandPalette.black,
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageHorizontal,
                          vertical: AppSpacing.pageVertical,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
