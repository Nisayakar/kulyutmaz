import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/risk_colors.dart';
import '../core/utils/error_message.dart';
import '../core/utils/snack_bar_helper.dart';
import '../providers/sms_protection_provider.dart';
import 'hero_card.dart';
import 'kul_mascot.dart';
import 'pulse_dot.dart';

class SmsProtectionCard extends ConsumerStatefulWidget {
  const SmsProtectionCard({super.key});

  @override
  ConsumerState<SmsProtectionCard> createState() => _SmsProtectionCardState();
}

class _SmsProtectionCardState extends ConsumerState<SmsProtectionCard> {
  bool _isBusy = false;

  Future<void> _toggle(bool value) async {
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(smsProtectionProvider.notifier);
    setState(() => _isBusy = true);
    try {
      if (value) {
        _showOutcome(messenger, await notifier.enable());
      } else {
        await notifier.disable();
        showAppSnackBar(messenger, AppStrings.smsProtectionDisabled);
      }
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showOutcome(
    ScaffoldMessengerState messenger,
    SmsProtectionOutcome outcome,
  ) {
    switch (outcome) {
      case SmsProtectionOutcome.enabled:
        showAppSnackBar(messenger, AppStrings.smsProtectionEnabled);
      case SmsProtectionOutcome.enabledWithoutNotifications:
        showAppSnackBar(
          messenger,
          AppStrings.smsProtectionWithoutNotifications,
        );
      case SmsProtectionOutcome.smsDenied:
        showAppSnackBar(messenger, AppStrings.smsDenied);
      case SmsProtectionOutcome.smsPermanentlyDenied:
        if (mounted) _showSettingsDialog();
    }
  }

  Future<void> _showSettingsDialog() async {
    final permissions = ref.read(permissionServiceProvider);
    final open = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.smsPermissionTitle),
        content: const Text(AppStrings.smsPermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.openSettings),
          ),
        ],
      ),
    );
    if (open == true) await permissions.openSettings();
  }

  @override
  Widget build(BuildContext context) {
    final protection = ref.watch(smsProtectionProvider);
    final isOn = protection.value ?? false;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return HeroCard(
      trailing: _mascot(isOn, isDark),
      footer: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _analyzeButton(context, isDark),
            ),
          ),
          const SizedBox(width: 8),
          MergeSemantics(
            child: Semantics(
              label: AppStrings.smsProtectionTitle,
              child: _switch(
                isOn,
                isDark,
                protection.isLoading || _isBusy ? null : _toggle,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PulseDot(
                color: isOn
                    ? RiskColors.dark.low
                    : Colors.white.withValues(alpha: 0.6),
                pulsing: isOn,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isOn
                      ? AppStrings.smsProtectionOnLabel
                      : AppStrings.smsProtectionOffLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isOn
                ? AppStrings.smsProtectionOnHeadline
                : AppStrings.smsProtectionOffHeadline,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _mascot(bool isOn, bool isDark) {
    final mascot = KulMascot(
      mood: isOn ? KulMood.calm : KulMood.sleepy,
      size: 128,
      showHalo: false,
    );
    if (!isDark) return mascot;

    // Koyu zeminde gövde kaybolmasın diye arkasına daire konur.
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        const Positioned(
          left: -11,
          right: -11,
          top: -11,
          bottom: -11,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.heroDarkBorder,
            ),
          ),
        ),
        mascot,
      ],
    );
  }

  Widget _analyzeButton(BuildContext context, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: isDark ? colorScheme.primary : Colors.white,
        foregroundColor: isDark ? colorScheme.onPrimary : colorScheme.primary,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      icon: const Icon(Icons.document_scanner_outlined),
      label: const Text(
        AppStrings.analyzeCardTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onPressed: () => context.push('/home/analyze'),
    );
  }

  /// Açık temada iz rengi kartın zeminiyle aynı olacağı için beyaz tonları
  /// kullanılır. Devre dışıyken temanın soluk görünümü kalır.
  Widget _switch(bool isOn, bool isDark, ValueChanged<bool>? onChanged) {
    WidgetStateProperty<Color?> whenEnabled(Color selected, Color other) =>
        WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          return states.contains(WidgetState.selected) ? selected : other;
        });

    return Switch(
      value: isOn,
      onChanged: onChanged,
      thumbColor: isDark
          ? null
          : whenEnabled(AppColors.brandOrange, Colors.white),
      trackColor: isDark
          ? null
          : whenEnabled(Colors.white, Colors.white.withValues(alpha: 0.3)),
    );
  }
}
