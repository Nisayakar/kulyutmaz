import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/sms_settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('boş ayarda eşik 60', () async {
    expect(await SmsSettingsStore().notificationThreshold(), 60);
  });

  test('eşik kaydedilir', () async {
    final store = SmsSettingsStore();
    await store.setNotificationThreshold(70);
    expect(await store.notificationThreshold(), 70);
  });

  test('seçenek dışı kayıt varsayılana döner', () async {
    SharedPreferences.setMockInitialValues({'notification_threshold': 55});
    expect(await SmsSettingsStore().notificationThreshold(), 60);
  });

  test('seçenek dışı değer yazılmaz', () async {
    final store = SmsSettingsStore();
    await store.setNotificationThreshold(70);
    await store.setNotificationThreshold(55);
    expect(await store.notificationThreshold(), 70);
  });
}
