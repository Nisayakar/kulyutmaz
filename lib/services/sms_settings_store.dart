import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/risk_constants.dart' as risk;

/// Otomatik SMS koruması ayarlarını cihazda saklar.
class SmsSettingsStore {
  static const _key = 'sms_protection_enabled';
  static const _thresholdKey = 'notification_threshold';

  Future<bool> isEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    return preferences.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_key, value);
  }

  /// `reload`, arka plandaki SMS işleyicisinin yeni değeri görmesi içindir.
  Future<int> notificationThreshold() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final value = preferences.getInt(_thresholdKey);
    return risk.notificationThresholdOptions.contains(value)
        ? value!
        : risk.notificationThreshold;
  }

  Future<void> setNotificationThreshold(int value) async {
    if (!risk.notificationThresholdOptions.contains(value)) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_thresholdKey, value);
  }
}
