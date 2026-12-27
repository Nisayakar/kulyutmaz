import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/risk_constants.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/app_role.dart';
import '../../models/risk_level.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kul_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/sms_protection_provider.dart';
import '../../services/notification_format.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/section_title.dart';

/// Ayarlar telefonda tutulur; bu ekran internet kullanmaz.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, required this.basePath});

  final String basePath;

  Future<void> _setNotifications(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    var granted = false;
    try {
      granted = await ref
          .read(accountNotificationsProvider.notifier)
          .set(value);
    } catch (_) {
      // İzin penceresi açılamazsa izin verilmemiş sayılır.
    }
    if (!granted) {
      showAppSnackBar(messenger, AppStrings.notificationPermissionDenied);
    }
  }

  Future<void> _removeBatteryRestriction(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await ref
          .read(permissionServiceProvider)
          .requestIgnoreBatteryOptimization();
    } catch (_) {
      // Pencere açılamazsa satırdaki durum değişmez.
    }
    container.invalidate(batteryOptimizationIgnoredProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final role = ref.watch(roleStateProvider).value?.role;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            const SectionTitle(AppStrings.appearanceSection),
            _themeCard(context, ref),
            const SectionTitle(AppStrings.notificationsTitle),
            _notificationsCard(context, ref, role),
            if (role == AppRole.user || role == AppRole.familyViewer) ...[
              const SectionTitle(AppStrings.settingsKulSection),
              _kulCard(ref),
            ],
            if (role == AppRole.user || role == AppRole.familyViewer) ...[
              const SectionTitle(AppStrings.protectionSection),
              _protectionCard(context, ref),
            ],
            const SizedBox(height: 24),
            Text(
              AppStrings.appVersionLabel,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rowIcon(BuildContext context, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;

    return IconBadge(
      icon: icon,
      background: colorScheme.surfaceContainerHigh,
      foreground: colorScheme.onSurface,
    );
  }

  /// Sığmayan yazı alt satıra bölünmek yerine küçülür.
  Widget _segmentLabel(String text) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );

  Widget _themeCard(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        // Yanlar dar tutulur; üç seçenek 360 dp'de tek satıra sığar.
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.themeLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              // Seçim simgesi kapalı; 360 dp'de yazılar satıra sığar.
              showSelectedIcon: false,
              style: const ButtonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: _segmentLabel(AppStrings.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: _segmentLabel(AppStrings.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: _segmentLabel(AppStrings.themeDark),
                ),
              ],
              selected: {ref.watch(themeModeProvider)},
              onSelectionChanged: (selection) =>
                  ref.read(themeModeProvider.notifier).set(selection.first),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationsCard(
    BuildContext context,
    WidgetRef ref,
    AppRole? role,
  ) {
    final enabled = ref.watch(accountNotificationsProvider);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            title: const Text(AppStrings.phoneNotificationsTitle),
            subtitle: const Text(AppStrings.phoneNotificationsSubtitle),
            value: enabled.value ?? true,
            onChanged: enabled.hasValue
                ? (value) => _setNotifications(context, ref, value)
                : null,
          ),
          if (role == AppRole.user) ...[
            const Divider(height: 1),
            const ListTile(
              title: Text(AppStrings.smsThresholdTitle),
              subtitle: Text(AppStrings.smsThresholdSubtitle),
            ),
            RadioGroup<int>(
              groupValue: ref.watch(notificationThresholdProvider).value,
              onChanged: (value) {
                if (value == null) return;
                ref.read(notificationThresholdProvider.notifier).set(value);
              },
              child: Column(
                children: [
                  for (final value in notificationThresholdOptions)
                    RadioListTile<int>(
                      value: value,
                      title: Text(thresholdLabel(value)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kulCard(WidgetRef ref) {
    final enabled = ref.watch(kulAiEnabledProvider);

    return Card(
      child: SwitchListTile(
        title: const Text(AppStrings.settingsKulAiTitle),
        subtitle: const Text(AppStrings.settingsKulAiSubtitle),
        value: enabled.value ?? true,
        onChanged: enabled.hasValue
            ? (value) => ref.read(kulAiEnabledProvider.notifier).set(value)
            : null,
      ),
    );
  }

  Widget _protectionCard(BuildContext context, WidgetRef ref) {
    final ignored =
        ref.watch(batteryOptimizationIgnoredProvider).value ?? false;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              AppStrings.protectionIntro,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          ListTile(
            leading: _rowIcon(context, Icons.battery_saver_outlined),
            title: const Text(AppStrings.batteryTitle),
            subtitle: Text(
              ignored ? AppStrings.batteryRemoved : AppStrings.batterySubtitle,
            ),
            trailing: ignored
                ? Icon(
                    Icons.check_circle,
                    color: riskLevelColor(context, RiskLevel.low),
                  )
                : null,
            onTap: ignored
                ? null
                : () => _removeBatteryRestriction(context, ref),
          ),
          const Divider(height: 1),
          ListTile(
            leading: _rowIcon(context, Icons.rocket_launch_outlined),
            title: const Text(AppStrings.autoStartTitle),
            subtitle: const Text(AppStrings.autoStartSubtitle),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => ref.read(permissionServiceProvider).openSettings(),
          ),
        ],
      ),
    );
  }
}
