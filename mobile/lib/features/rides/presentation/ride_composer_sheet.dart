import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../profile/data/profile_repository_provider.dart';
import '../../vehicles/data/vehicles_repository.dart';
import '../data/marketplace_api.dart';
import '../domain/marketplace_models.dart';
import '../domain/marrakech_trip.dart';
import 'marrakech_map_screen.dart';

/// Opens the request (passenger) or offer (driver) composer as a bottom sheet.
/// Resolves to `true` once the listing is published.
Future<bool> showRideComposer(BuildContext context, {required bool isOffer}) async {
  final published = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => RideComposerSheet(isOffer: isOffer),
  );
  return published ?? false;
}

enum _QuickTime { in30, in1h, tomorrow8, other }

/// Three short steps, one decision at a time: where, when, then details.
class RideComposerSheet extends ConsumerStatefulWidget {
  const RideComposerSheet({required this.isOffer, super.key});

  final bool isOffer;

  @override
  ConsumerState<RideComposerSheet> createState() => _RideComposerSheetState();
}

class _RideComposerSheetState extends ConsumerState<RideComposerSheet> {
  static const _vehicleCodes = ['MOTO', 'CAR', 'ANY'];
  static const _quickPrices = [10.0, 15.0, 20.0, 30.0];
  static const _maxSeats = 4;

  final _notes = TextEditingController();
  int _step = 0;
  bool _forward = true;
  bool _touched = false;
  bool _publishing = false;

  CampusDirection _direction = CampusDirection.toCampus;
  EmsiCampus _campus = EmsiCampus.centre;
  LatLng? _cityPoint;

  _QuickTime _quick = _QuickTime.in1h;
  late DateTime _departure = _quickDeparture(_QuickTime.in1h);

  late int _vehicle = widget.isOffer ? 1 : 2;
  String? _vehicleId;
  int _seats = 1;
  double _priceDh = 15;
  String? _priceError;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    try {
      final profile = await ref.read(profileRepositoryProvider).loadProfile();
      if (!mounted || _touched) return;
      setState(() {
        _campus = profile.preferredCampus == 'TARGA' ? EmsiCampus.targa : EmsiCampus.centre;
        if (!widget.isOffer) {
          _vehicle = switch (profile.preferredVehicle) {
            'MOTO' => 0,
            'CAR' => 1,
            _ => 2,
          };
        }
      });
    } catch (_) {
      /* Defaults are optional: publishing works without them. */
    }
  }

  void _edit(VoidCallback update) => setState(() {
    _touched = true;
    update();
  });

  static DateTime _quickDeparture(_QuickTime quick) {
    final now = DateTime.now();
    return switch (quick) {
      _QuickTime.in30 => now.add(const Duration(minutes: 30)),
      _QuickTime.in1h => now.add(const Duration(hours: 1)),
      _QuickTime.tomorrow8 => DateTime(now.year, now.month, now.day + 1, 8),
      _QuickTime.other => now.add(const Duration(hours: 1)),
    };
  }

  String _campusName(EmsiCampus campus, AppLocalizations l) =>
      campus == EmsiCampus.targa ? l.campusTarga : l.campusCentre;

  bool get _canContinue => switch (_step) {
    0 => _cityPoint != null,
    1 => _departure.isAfter(DateTime.now()),
    _ => true,
  };

  void _goTo(int step) => setState(() {
    _forward = step > _step;
    _step = step;
  });

  Future<void> _chooseCityPoint() async {
    final l = AppLocalizations.of(context);
    final point = await Navigator.of(context, rootNavigator: true).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => MarrakechMapScreen(
          campus: _campus,
          direction: _direction,
          campusLabel: _campusName(_campus, l),
          initialPoint: _cityPoint,
        ),
      ),
    );
    if (mounted && point != null) _edit(() => _cityPoint = point);
  }

  Future<void> _pickOtherDeparture() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: DateUtils.dateOnly(_departure),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_departure),
    );
    if (!mounted || time == null) return;
    _edit(() {
      _quick = _QuickTime.other;
      _departure = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _publish() async {
    final l = AppLocalizations.of(context);
    if (widget.isOffer && _priceDh <= 0) {
      setState(() => _priceError = l.composerPriceMustBePositive);
      return;
    }
    if (_quick != _QuickTime.other) _departure = _quickDeparture(_quick);
    if (!_departure.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.departureMustBeFuture)));
      _goTo(1);
      return;
    }
    setState(() => _publishing = true);
    try {
      await ref.read(marketplaceApiProvider).publish(
        kind: widget.isOffer ? ListingKind.offer : ListingKind.request,
        trip: MarrakechTrip(campus: _campus, direction: _direction, cityPoint: _cityPoint!),
        departure: _departure,
        seats: _seats,
        vehicle: _vehicleCodes[_vehicle],
        notes: _notes.text.trim(),
        pricePerSeat: widget.isOffer ? _priceDh : null,
        vehicleId: widget.isOffer ? _vehicleId : null,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.publishRideError)));
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final titles = [l.composerStepWhere, l.composerStepWhen, l.composerStepDetails];
    final last = _step == 2;

    // Stay above the keyboard, or else above the phone's navigation buttons.
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final systemBar = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + (bottomInset > systemBar ? bottomInset : systemBar)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.isOffer ? l.composerOfferTitle : l.composerRequestTitle,
                  style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                ),
              ),
              Semantics(
                label: l.composerStepCounter(_step + 1),
                child: Row(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < 3; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        width: i == _step ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i <= _step
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              titles[_step],
              key: ValueKey(_step),
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(_step);
                  final from = Offset((incoming == _forward) ? .25 : -.25, 0);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(begin: from, end: Offset.zero).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    0 => _whereStep(l),
                    1 => _whenStep(l),
                    _ => _detailsStep(l),
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 12,
            children: [
              if (_step > 0)
                TextButton(
                  onPressed: _publishing ? null : () => _goTo(_step - 1),
                  child: Text(l.composerBack),
                ),
              Expanded(
                child: PrimaryButton(
                  key: const ValueKey('composer-primary'),
                  label: last
                      ? (widget.isOffer ? l.publishOffer : l.publishRequest)
                      : l.composerNext,
                  icon: last ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  expanded: true,
                  isLoading: _publishing,
                  onPressed: !_canContinue
                      ? null
                      : last
                      ? _publish
                      : () => _goTo(_step + 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _whereStep(AppLocalizations l) {
    final theme = Theme.of(context);
    final toCampus = _direction == CampusDirection.toCampus;
    final point = _cityPoint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        SegmentedButton<CampusDirection>(
          expandedInsets: EdgeInsets.zero,
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: CampusDirection.toCampus, label: Text(l.towardCampus)),
            ButtonSegment(value: CampusDirection.fromCampus, label: Text(l.fromCampus)),
          ],
          selected: {_direction},
          onSelectionChanged: (selection) => _edit(() => _direction = selection.single),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            key: const ValueKey('composer-city-point'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                point == null ? Icons.place_outlined : Icons.check_circle_rounded,
                key: ValueKey(point == null),
                color: theme.colorScheme.primary,
              ),
            ),
            title: Text(toCampus ? l.tripOrigin : l.tripDestination),
            subtitle: Text(point == null ? l.chooseMapPoint : l.ridePointReady),
            trailing: Icon(Icons.chevron_right_rounded, color: theme.colorScheme.primary),
            onTap: _chooseCityPoint,
          ),
        ),
        Text(l.composerCampusLabel, style: theme.textTheme.titleSmall),
        Row(
          spacing: 10,
          children: [
            for (final campus in EmsiCampus.values)
              Expanded(
                child: _ChoiceTile(
                  key: ValueKey('composer-campus-${campus.name}'),
                  selected: _campus == campus,
                  icon: Icons.school_rounded,
                  label: _campusName(campus, l).replaceFirst('EMSI Marrakech ', ''),
                  onTap: () => _edit(() => _campus = campus),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _whenStep(AppLocalizations l) {
    final theme = Theme.of(context);
    final shown = _quick == _QuickTime.other ? _departure : _quickDeparture(_quick);
    final labels = {
      _QuickTime.in30: l.composerWhenIn30,
      _QuickTime.in1h: l.composerWhenIn1h,
      _QuickTime.tomorrow8: l.composerWhenTomorrow8,
      _QuickTime.other: l.composerWhenOther,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Container(
            key: ValueKey('${shown.day}-${shown.hour}-${shown.minute}'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              spacing: 14,
              children: [
                Icon(Icons.schedule_rounded, color: theme.colorScheme.primary, size: 30),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        toBeginningOfSentenceCase(DateFormat.MMMMEEEEd('fr').format(shown)),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        DateFormat.Hm('fr').format(shown),
                        style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in labels.entries)
              ChoiceChip(
                key: ValueKey('composer-when-${entry.key.name}'),
                label: Text(entry.value),
                selected: _quick == entry.key,
                onSelected: (_) => entry.key == _QuickTime.other
                    ? _pickOtherDeparture()
                    : _edit(() {
                        _quick = entry.key;
                        _departure = _quickDeparture(entry.key);
                      }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _detailsStep(AppLocalizations l) {
    final theme = Theme.of(context);
    final owned = widget.isOffer ? ref.watch(vehiclesProvider) : null;
    final ownedList = owned?.value ?? const [];
    if (widget.isOffer && _vehicleId == null && ownedList.isNotEmpty) {
      final first = ownedList.first;
      _vehicleId = first.id;
      _vehicle = first.type == 'MOTO' ? 0 : 1;
    }
    final selectedVehicle = ownedList.where((v) => v.id == _vehicleId).firstOrNull;
    final maxSeats = _vehicle == 0
        ? 1
        : selectedVehicle == null
        ? _maxSeats
        : selectedVehicle.seats.clamp(1, _maxSeats);
    if (_seats > maxSeats) _seats = maxSeats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (widget.isOffer) ...[
          Text(l.tripVehicleLabel, style: theme.textTheme.titleSmall),
          if (owned!.isLoading) const LinearProgressIndicator(),
          if (owned.hasValue && ownedList.isEmpty)
            OutlinedButton.icon(
              onPressed: () async {
                await context.push(AppRoutes.vehicles);
                ref.invalidate(vehiclesProvider);
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(l.rideAddVehicle),
            ),
          if (ownedList.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final vehicle in ownedList)
                  ChoiceChip(
                    avatar: Icon(
                      vehicle.type == 'MOTO' ? Icons.two_wheeler_rounded : Icons.directions_car_rounded,
                      size: 18,
                    ),
                    label: Text('${vehicle.brand} ${vehicle.model}'),
                    selected: _vehicleId == vehicle.id,
                    onSelected: (_) => _edit(() {
                      _vehicleId = vehicle.id;
                      _vehicle = vehicle.type == 'MOTO' ? 0 : 1;
                    }),
                  ),
              ],
            ),
          Text(l.composerPricePerSeat, style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final price in _quickPrices)
                ChoiceChip(
                  label: Text(l.composerPriceValue(price.toStringAsFixed(0))),
                  selected: _priceDh == price,
                  onSelected: (_) => _edit(() {
                    _priceDh = price;
                    _priceError = null;
                  }),
                ),
            ],
          ),
          _Stepper(
            value: l.composerPriceValue(
              _priceDh == _priceDh.roundToDouble()
                  ? _priceDh.toStringAsFixed(0)
                  : _priceDh.toStringAsFixed(2),
            ),
            onMinus: _priceDh > 5
                ? () => _edit(() {
                    _priceDh -= 5;
                    _priceError = null;
                  })
                : null,
            onPlus: () => _edit(() {
              _priceDh += 5;
              _priceError = null;
            }),
          ),
          if (_priceError != null)
            Text(_priceError!, style: TextStyle(color: theme.colorScheme.error)),
        ] else ...[
          Text(l.vehiclePreference, style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              for (final (index, label) in [l.vehicleMotorcycle, l.vehicleCar, l.vehicleAny].indexed)
                ChoiceChip(
                  label: Text(label),
                  selected: _vehicle == index,
                  onSelected: (_) => _edit(() => _vehicle = index),
                ),
            ],
          ),
        ],
        Text(l.seatCount, style: theme.textTheme.titleSmall),
        _Stepper(
          value: l.seatsValue(_seats),
          minusTooltip: l.removeSeat,
          plusTooltip: l.addSeat,
          onMinus: _seats > 1 ? () => _edit(() => _seats--) : null,
          onPlus: _seats < maxSeats ? () => _edit(() => _seats++) : null,
        ),
        TextField(
          controller: _notes,
          onChanged: (_) => _touched = true,
          maxLength: 500,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: l.optionalMessage,
            hintText: l.demoRideMessage,
            prefixIcon: const Icon(Icons.chat_bubble_outline_rounded),
          ),
        ),
      ],
    );
  }
}

/// Selectable tile with an animated border and tint.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? scheme.primaryContainer.withValues(alpha: .55) : scheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            spacing: 6,
            children: [
              Icon(icon, color: selected ? scheme.primary : scheme.onSurfaceVariant),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "[–]  value  [+]" row used for seats and price.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.minusTooltip,
    this.plusTooltip,
  });

  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final String? minusTooltip;
  final String? plusTooltip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: minusTooltip,
          onPressed: onMinus,
          icon: const Icon(Icons.remove_rounded),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              value,
              key: ValueKey(value),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        IconButton.filledTonal(
          tooltip: plusTooltip,
          onPressed: onPlus,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
