import 'package:shared_preferences/shared_preferences.dart';

/// Otomatik SMS koruması ayarını cihazda saklar.
class SmsSettingsStore {
  static const _key = 'sms_protection_enabled';

  Future<bool> isEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    return preferences.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_key, value);
  }
}
