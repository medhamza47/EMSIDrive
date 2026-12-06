import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/brand_palette.dart';

/// Quiet white canvas with a restrained Marrakech road motif near the bottom.
/// The artwork stays decorative and never intercepts input.
class AppBackground extends StatelessWidget {
  const AppBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const ColoredBox(color: BrandPalette.white),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 250,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.18,
              child: Image.asset(
                AppAssets.loginBackground,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 250,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    BrandPalette.white,
                    BrandPalette.white.withValues(alpha: 0),
                  ],
                  stops: const <double>[0, 0.72],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
