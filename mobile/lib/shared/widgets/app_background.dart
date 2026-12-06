import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/brand_palette.dart';

/// Quiet white canvas with a restrained Marrakech road motif near the bottom.
/// The artwork stays decorative and never intercepts input.
class AppBackground extends StatelessWidget {
  const AppBackground({
    required this.child,
    this.showFullArtwork = false,
    super.key,
  });

  final Widget child;
  final bool showFullArtwork;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const ColoredBox(color: BrandPalette.white),
        if (showFullArtwork)
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final screenHeight = constraints.maxHeight;
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Positioned.fill(
                      child: Transform.translate(
                        offset: Offset(0, -screenHeight * .19),
                        child: Transform.scale(
                          scaleY: 1.18,
                          alignment: Alignment.topCenter,
                          child: IgnorePointer(
                            child: Image.asset(
                              AppAssets.loginBackground,
                              fit: BoxFit.fill,
                              alignment: Alignment.topCenter,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: screenHeight * .6,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minWidth: screenWidth,
                          maxWidth: screenWidth,
                          minHeight: screenHeight,
                          maxHeight: screenHeight,
                          child: Transform.translate(
                            offset: Offset(0, -screenHeight * .11),
                            child: Transform.scale(
                              scaleY: .76,
                              alignment: Alignment.topCenter,
                              child: SizedBox(
                                width: screenWidth,
                                height: screenHeight,
                                child: IgnorePointer(
                                  child: Image.asset(
                                    AppAssets.loginBackground,
                                    fit: BoxFit.fill,
                                    alignment: Alignment.topCenter,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      width: screenWidth * .42,
                      height: screenHeight * .12,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topLeft,
                          minWidth: 0,
                          maxWidth: screenWidth,
                          minHeight: 0,
                          maxHeight: screenHeight,
                          child: SizedBox(
                            width: screenWidth,
                            height: screenHeight,
                            child: IgnorePointer(
                              child: Image.asset(
                                AppAssets.loginBackground,
                                fit: BoxFit.fill,
                                alignment: Alignment.topLeft,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: screenHeight * .46,
                      height: screenHeight * .33,
                      child: const ColoredBox(color: BrandPalette.white),
                    ),
                  ],
                );
              },
            ),
          )
        else ...<Widget>[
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
        ],
        Positioned.fill(child: child),
      ],
    );
  }
}
