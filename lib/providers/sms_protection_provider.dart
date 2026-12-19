import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/permission_service.dart';
import '../services/risk_notification_service.dart';
import '../services/shared_text_service.dart';
import '../services/sms_monitor_service.dart';
import '../services/sms_settings_store.dart';
import 'analysis_provider.dart';

final permissionServiceProvider = Provider<PermissionService>(
  (ref) => PermissionService(),
);

final smsSettingsStoreProvider = Provider<SmsSettingsStore>(
  (ref) => SmsSettingsStore(),
);

final riskNotificationServiceProvider = Provider<RiskNotificationService>(
  (ref) => RiskNotificationService(),
);

final smsMonitorServiceProvider = Provider<SmsMonitorService>(
  (ref) => SmsMonitorService(ref.watch(riskNotificationServiceProvider)),
);

final sharedTextServiceProvider = Provider<SharedTextService>(
  (ref) => SharedTextService(),
);

/// Dinleyici bir kez kurulduğu için, yeniden oluşturulmayan bir `Ref` kullanır.
final _historyRefreshProvider = Provider<void Function()>(
  (ref) =>
      () => ref.invalidate(analysisHistoryProvider),
);

enum SmsProtectionOutcome {
  enabled,
  enabledWithoutNotifications,
  smsDenied,
  smsPermanentlyDenied,
}

class SmsProtectionNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final settings = ref.watch(smsSettingsStoreProvider);
    final permissions = ref.watch(permissionServiceProvider);
    final enabled = await settings.isEnabled();
    final granted = await permissions.isSmsGranted();
    if (enabled && granted) {
      _startMonitor();
      return true;
    }
    if (enabled) await settings.setEnabled(false);
    return false;
  }

  Future<SmsProtectionOutcome> enable() async {
    final permissions = ref.read(permissionServiceProvider);
    final status = await permissions.requestSms();
    if (status.isPermanentlyDenied) {
      return SmsProtectionOutcome.smsPermanentlyDenied;
    }
    if (!status.isGranted) return SmsProtectionOutcome.smsDenied;
    final notificationsGranted = await permissions.requestNotification();
    await ref.read(smsSettingsStoreProvider).setEnabled(true);
    _startMonitor();
    state = const AsyncData(true);
    return notificationsGranted
        ? SmsProtectionOutcome.enabled
        : SmsProtectionOutcome.enabledWithoutNotifications;
  }

  Future<void> disable() async {
    await ref.read(smsSettingsStoreProvider).setEnabled(false);
    state = const AsyncData(false);
  }

  void _startMonitor() => ref
      .read(smsMonitorServiceProvider)
      .start(onProcessed: ref.read(_historyRefreshProvider));
}

final smsProtectionProvider =
    AsyncNotifierProvider<SmsProtectionNotifier, bool>(
      SmsProtectionNotifier.new,
      retry: (retryCount, error) => null,
    );
