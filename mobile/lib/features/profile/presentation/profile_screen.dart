import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/flow_page.dart';
import '../../../shared/widgets/outline_button.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/form_section.dart';
import '../../notifications/presentation/push_setting.dart';
import '../../reports/presentation/report_screens.dart';
import '../application/profile_controller.dart';
import 'profile_edit_screen.dart';
import '../../auth/application/biometric_settings_controller.dart';
import '../../auth/data/auth_repository_provider.dart';
import '../../schedule/application/saved_timetable_provider.dart';
import '../../schedule/domain/schedule_models.dart';
import '../../schedule/presentation/schedule_error.dart';
import '../../schedule/presentation/import_job_card.dart';
import '../../auth/presentation/biometric_offer_host.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on Exception {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).signOutError)),
      );
      return;
    }
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FlowPage(
      title: l.navProfile,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(
                  l.appearanceTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text(l.appearanceLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text(l.appearanceDark),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.phone_android),
                      label: Text(l.appearanceSystem),
                    ),
                  ],
                  selected: {ref.watch(themeModeProvider)},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) async {
                    try {
                      await ref
                          .read(themeModeProvider.notifier)
                          .choose(selection.single);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l.appearanceSaveError)),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const ImportJobCard(),
        ref
            .watch(profileControllerProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profileFailure(l, error)),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(profileControllerProvider),
                      child: Text(l.retryLabel),
                    ),
                  ],
                ),
              ),
              data: (profile) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        spacing: 10,
                        children: [
                          Avatar.xl(
                            name: profile.fullName,
                            imageUrl: profile.photoUrl,
                            showBorder: false,
                          ),
                          Text(
                            profile.fullName,
                            style: Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            profile.email,
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          if (profile.rating != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l.tripRatingLabel(
                                    profile.rating!.toStringAsFixed(1),
                                    profile.ratingCount,
                                  ),
                                ),
                              ],
                            ),
                          if (profile.major?.isNotEmpty ?? false)
                            Chip(label: Text(profile.major!)),
                        ],
                      ),
                    ),
                  ),
                  PrimaryButton(
                    label: l.profileEdit,
                    icon: Icons.edit_outlined,
                    onPressed: () => context.push(AppRoutes.profileEdit),
                  ),
                  FormSection(
                    title: l.profilePersonal,
                    icon: Icons.person_outline,
                    children: [
                      _ProfileValue(
                        icon: Icons.phone_outlined,
                        label: l.phoneNumberLabel,
                        value: profile.phoneNumber ?? l.profileNotSet,
                      ),
                      _ProfileValue(
                        icon: Icons.school_outlined,
                        label: l.profileMajor,
                        value: profile.major ?? l.profileNotSet,
                      ),
                      _ProfileValue(
                        icon: Icons.calendar_today_outlined,
                        label: l.profileYear,
                        value: profile.academicYear ?? l.profileNotSet,
                      ),
                    ],
                  ),
                  FormSection(
                    title: l.profilePreferences,
                    icon: Icons.tune_rounded,
                    children: [
                      _ProfileValue(
                        icon: Icons.location_on_outlined,
                        label: l.profileCampus,
                        value: switch (profile.preferredCampus) {
                          'TARGA' => l.campusTarga,
                          'CENTRE' => l.campusCentre,
                          _ => l.profileNoPreference,
                        },
                      ),
                      _ProfileValue(
                        icon: Icons.directions_car_outlined,
                        label: l.vehiclePreference,
                        value: switch (profile.preferredVehicle) {
                          'MOTO' => l.vehicleMotorcycle,
                          'CAR' => l.vehicleCar,
                          'ANY' => l.vehicleAny,
                          _ => l.profileNoPreference,
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                const Icon(Icons.calendar_month_rounded, size: 36),
                Text(
                  l.scheduleTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(l.timetableProfileHint),
                ref
                    .watch(savedTimetableProvider)
                    .when(
                      loading: () => const LinearProgressIndicator(),
                      error: (error, _) => Column(
                        children: [
                          Text(scheduleError(context, error)),
                          TextButton(
                            onPressed: () =>
                                ref.invalidate(savedTimetableProvider),
                            child: Text(l.retryLabel),
                          ),
                        ],
                      ),
                      data: (timetable) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          if (timetable != null) ...[
                            Text(
                              timetable.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (timetable.validFrom != null &&
                                timetable.validUntil != null)
                              Text(
                                '${Timetable.date(timetable.validFrom!)} — ${Timetable.date(timetable.validUntil!)}',
                              ),
                            TextButton.icon(
                              onPressed: () => context.push(AppRoutes.planning),
                              icon: const Icon(Icons.calendar_view_week),
                              label: Text(l.navPlanning),
                            ),
                            FilledButton.icon(
                              onPressed: () =>
                                  context.push(AppRoutes.suggestions),
                              icon: const Icon(Icons.directions_car),
                              label: Text(l.searchSharedTrips),
                            ),
                          ] else
                            Text(l.planningEmptyHint),
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.push(AppRoutes.scheduleImport),
                            icon: const Icon(Icons.edit_calendar_outlined),
                            label: Text(
                              timetable == null
                                  ? l.planningImport
                                  : l.planningManage,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
        const _BiometricSetting(),
        OutlineButton(
          label: l.vehiclesTitle,
          icon: Icons.directions_car_outlined,
          onPressed: () => context.push(AppRoutes.vehicles),
        ),
        const PushSetting(),
        OutlineButton(
          label: l.myReports,
          icon: Icons.flag_outlined,
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const MyReportsScreen()),
          ),
        ),
        OutlineButton(
          label: l.signOutLabel,
          icon: Icons.logout,
          onPressed: _signingOut ? null : _signOut,
        ),
      ],
    );
  }
}

/// Switch turning the fingerprint unlock of the saved session on or off.
class _BiometricSetting extends ConsumerStatefulWidget {
  const _BiometricSetting();

  @override
  ConsumerState<_BiometricSetting> createState() => _BiometricSettingState();
}

class _BiometricSettingState extends ConsumerState<_BiometricSetting> {
  bool _saving = false;

  Future<void> _toggle(bool enabled) async {
    final l = AppLocalizations.of(context);
    if (!enabled &&
        !await confirmBiometricUnlink(
          context,
          title: l.biometricDisableTitle,
          body: l.biometricDisableBody,
          confirm: l.biometricDisableConfirm,
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => _saving = true);
    final result = await ref
        .read(biometricSettingsProvider.notifier)
        .setEnabled(enabled, prompt: l.biometricEnablePrompt);
    if (!mounted) return;
    setState(() => _saving = false);
    final message = biometricResultMessage(l, result, enabling: enabled);
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(biometricSettingsProvider).value;
    if (settings == null) return const SizedBox.shrink();
    return FormSection(
      title: l.biometricSecurityTitle,
      icon: Icons.lock_outline,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.fingerprint),
          title: Text(l.biometricSettingTitle),
          subtitle: Text(
            settings.available
                ? l.biometricSettingSubtitle
                : l.biometricSettingUnavailable,
          ),
          value: settings.enabled,
          // Turning it off stays possible even if the sensor disappeared.
          onChanged: _saving || (!settings.available && !settings.enabled)
              ? null
              : _toggle,
        ),
      ],
    );
  }
}

class _ProfileValue extends StatelessWidget {
  const _ProfileValue({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        icon,
        size: 20,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(value, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    ],
  );
}
