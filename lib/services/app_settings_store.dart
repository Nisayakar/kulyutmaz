import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/kul_buddy_position.dart';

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

/// Tema, bildirim ve Kül ayarlarını cihazda saklar.
class AppSettingsStore {
  static const _themeKey = 'theme_mode';
  static const _notificationsKey = 'account_notifications_enabled';
  static const _permissionAskedKey = 'notification_permission_asked';
  static const _kulAiKey = 'kul_ai_enabled';
  static const _kulVoiceNameKey = 'kul_voice_name';
  static const _kulVoicePitchKey = 'kul_voice_pitch';
  static const _kulBuddyPositionKey = 'kul_buddy_position';

  static const minVoicePitch = 0.7;
  static const maxVoicePitch = 1.3;
  static const defaultVoicePitch = 0.95;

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

  /// Hazır cevabı olmayan sorular yapay zekâya sorulsun mu.
  Future<bool> kulAiEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_kulAiKey) ?? true;
  }

  Future<void> setKulAiEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_kulAiKey, value);
  }

  /// null: telefonun varsayılan sesi.
  Future<String?> kulVoiceName() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_kulVoiceNameKey);
  }

  Future<void> setKulVoiceName(String? name) async {
    final preferences = await SharedPreferences.getInstance();
    if (name == null) {
      await preferences.remove(_kulVoiceNameKey);
    } else {
      await preferences.setString(_kulVoiceNameKey, name);
    }
  }

  Future<double> kulVoicePitch() async {
    final preferences = await SharedPreferences.getInstance();
    final pitch = preferences.getDouble(_kulVoicePitchKey) ?? defaultVoicePitch;
    return pitch.clamp(minVoicePitch, maxVoicePitch);
  }

  Future<void> setKulVoicePitch(double pitch) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(
      _kulVoicePitchKey,
      pitch.clamp(minVoicePitch, maxVoicePitch),
    );
  }

  /// Kayıt yoksa veya bozuksa null.
  Future<KulBuddyPosition?> kulBuddyPosition() async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString(_kulBuddyPositionKey);
    if (json == null) return null;
    try {
      return KulBuddyPosition.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> setKulBuddyPosition(KulBuddyPosition position) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _kulBuddyPositionKey,
      jsonEncode(position.toJson()),
    );
  }

  Future<void> clearKulBuddyPosition() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_kulBuddyPositionKey);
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
