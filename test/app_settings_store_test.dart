import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/app_settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('boş ayarlarda varsayılanlar', () async {
    final store = AppSettingsStore();
    expect(await store.themeMode(), ThemeMode.system);
    expect(await store.accountNotificationsEnabled(), isTrue);
    expect(await store.notificationPermissionAsked(), isFalse);
  });

  test('tema kaydedilir', () async {
    final store = AppSettingsStore();
    await store.setThemeMode(ThemeMode.dark);
    expect(await store.themeMode(), ThemeMode.dark);
  });

  test('bilinmeyen kayıt sistem temasıdır', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'mavi'});
    expect(await AppSettingsStore().themeMode(), ThemeMode.system);
  });

  test('tema kodları karşılıklı tutarlıdır', () {
    for (final mode in ThemeMode.values) {
      expect(themeModeFromCode(themeModeCode(mode)), mode);
    }
    expect(themeModeFromCode(null), ThemeMode.system);
  });
}
