import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_settings_store.dart';
import 'sms_protection_provider.dart';

final appSettingsStoreProvider = Provider<AppSettingsStore>(
  (ref) => AppSettingsStore(),
);

/// `main.dart` kayıtlı temayla değiştirir.
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialThemeModeProvider);

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await ref.read(appSettingsStoreProvider).setThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class AccountNotificationsNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() =>
      ref.watch(appSettingsStoreProvider).accountNotificationsEnabled();

  /// Açılırken bildirim izni verilmediyse `false` döner.
  Future<bool> set(bool value) async {
    final permissions = ref.read(permissionServiceProvider);
    await ref
        .read(appSettingsStoreProvider)
        .setAccountNotificationsEnabled(value);
    state = AsyncData(value);
    return value ? permissions.requestNotification() : true;
  }
}

final accountNotificationsProvider =
    AsyncNotifierProvider<AccountNotificationsNotifier, bool>(
      AccountNotificationsNotifier.new,
    );

class NotificationThresholdNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() =>
      ref.watch(smsSettingsStoreProvider).notificationThreshold();

  Future<void> set(int value) async {
    await ref.read(smsSettingsStoreProvider).setNotificationThreshold(value);
    state = AsyncData(value);
  }
}

final notificationThresholdProvider =
    AsyncNotifierProvider<NotificationThresholdNotifier, int>(
      NotificationThresholdNotifier.new,
    );

final batteryOptimizationIgnoredProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(permissionServiceProvider).isBatteryOptimizationIgnored(),
  retry: (retryCount, error) => null,
);
