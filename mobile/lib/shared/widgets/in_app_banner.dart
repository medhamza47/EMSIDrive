import 'package:flutter/material.dart';

/// Small card that slides down from the top of the screen, like an in-app
/// message notification: tap to open, swipe up to dismiss, hides by itself.
/// Only one banner is shown at a time; a new one replaces the previous.
abstract final class InAppBanner {
  static OverlayEntry? _current;

  static void show(
    BuildContext context, {
    required Widget leading,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Duration visibleFor = const Duration(seconds: 4),
  }) {
    hide();
    final overlay = Overlay.of(context, rootOverlay: true);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _BannerHost(
        leading: leading,
        title: title,
        subtitle: subtitle,
        onTap: onTap,
        visibleFor: visibleFor,
        onGone: () {
          if (_current == entry) _current = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  /// Removes the banner on screen, if any, without animation.
  static void hide() {
    final current = _current;
    _current = null;
    if (current != null && current.mounted) current.remove();
  }
}

class _BannerHost extends StatefulWidget {
  const _BannerHost({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.visibleFor,
    required this.onGone,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Duration visibleFor;
  final VoidCallback onGone;

  @override
  State<_BannerHost> createState() => _BannerHostState();
}

class _BannerHostState extends State<_BannerHost>
    with TickerProviderStateMixin {
  late final _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 200),
  )..forward();
  late final _curve = CurvedAnimation(
    parent: _slide,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  // Times how long the banner stays: an animation, so no timer outlives it.
  late final AnimationController _hold;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _hold = AnimationController(vsync: this, duration: widget.visibleFor)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _dismiss();
      })
      ..forward();
  }

  Future<void> _dismiss() async {
    if (_leaving) return;
    _leaving = true;
    _hold.stop();
    await _slide.reverse();
    widget.onGone();
  }

  @override
  void dispose() {
    _curve.dispose();
    _slide.dispose();
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -1.3),
              end: Offset.zero,
            ).animate(_curve),
            child: FadeTransition(
              opacity: _curve,
              child: GestureDetector(
                key: const ValueKey('in-app-banner'),
                onTap: () {
                  widget.onTap?.call();
                  _dismiss();
                },
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < 0) _dismiss();
                },
                child: Material(
                  color: scheme.surface,
                  elevation: 6,
                  shadowColor: Colors.black26,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border(
                        left: BorderSide(color: scheme.primary, width: 4),
                      ),
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        widget.leading,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            spacing: 2,
                            children: [
                              Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (widget.subtitle case final subtitle?)
                                Text(
                                  subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
