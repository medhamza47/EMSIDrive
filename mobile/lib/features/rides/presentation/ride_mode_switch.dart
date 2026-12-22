import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../application/ride_mode_provider.dart';

/// "Passager | Conducteur" pill. The highlight slides to the chosen side so
/// the change of mode is felt, not just read.
class RideModeSwitch extends StatelessWidget {
  const RideModeSwitch({required this.mode, required this.onChanged, super.key});

  final RideMode mode;
  final ValueChanged<RideMode> onChanged;

  static const _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final driver = mode == RideMode.driver;

    Widget side(RideMode value, IconData icon, String label) {
      final selected = mode == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: InkWell(
            key: ValueKey('ride-mode-${value.name}'),
            borderRadius: BorderRadius.circular(28),
            onTap: selected ? null : () => onChanged(value),
            child: SizedBox(
              height: 48,
              child: AnimatedDefaultTextStyle(
                duration: _duration,
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    AnimatedSwitcher(
                      duration: _duration,
                      child: Icon(
                        icon,
                        key: ValueKey(selected),
                        size: 20,
                        color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(label),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: _duration,
              curve: Curves.easeOutCubic,
              alignment: driver ? Alignment.centerRight : Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: .5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: .25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              side(RideMode.passenger, Icons.hail_rounded, l.rideModePassenger),
              side(RideMode.driver, Icons.directions_car_rounded, l.rideModeDriver),
            ],
          ),
        ],
      ),
    );
  }
}
