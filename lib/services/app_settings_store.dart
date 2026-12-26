import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

ThemeMode themeModeFromCode(String? code) => switch (code) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

String themeModeCode(ThemeMode mode) => switch (mode) {
  ThemeMode.system => 'system',
  ThemeMode.light => 'light',
  ThemeMode.dark => 'dark',
};

/// Tema ve bildirim ayarlarını cihazda saklar.
class AppSettingsStore {
  static const _themeKey = 'theme_mode';
  static const _notificationsKey = 'account_notifications_enabled';
  static const _permissionAskedKey = 'notification_permission_asked';

  Future<ThemeMode> themeMode() async {
    final preferences = await SharedPreferences.getInstance();
    return themeModeFromCode(preferences.getString(_themeKey));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, themeModeCode(mode));
  }

  Future<bool> accountNotificationsEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_notificationsKey) ?? true;
  }

  Future<void> setAccountNotificationsEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_notificationsKey, value);
  }

  Future<bool> notificationPermissionAsked() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_permissionAskedKey) ?? false;
  }

  Future<void> setNotificationPermissionAsked(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_permissionAskedKey, value);
  }
}
