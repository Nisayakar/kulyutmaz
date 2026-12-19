import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/error_message.dart';
import '../core/utils/snack_bar_helper.dart';
import '../providers/sms_protection_provider.dart';
import 'icon_badge.dart';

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

    return Card(
      child: SwitchListTile(
        secondary: const IconBadge(icon: Icons.sms_outlined),
        title: const Text(AppStrings.smsProtectionTitle),
        subtitle: Text(
          isOn ? AppStrings.smsProtectionOn : AppStrings.smsProtectionOff,
        ),
        value: isOn,
        onChanged: protection.isLoading || _isBusy ? null : _toggle,
      ),
    );
  }
}
