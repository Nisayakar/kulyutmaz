import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/kul_buddy_position.dart';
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

  test('akıllı cevaplar varsayılan açıktır ve kaydedilir', () async {
    final store = AppSettingsStore();
    expect(await store.kulAiEnabled(), isTrue);
    await store.setKulAiEnabled(false);
    expect(await store.kulAiEnabled(), isFalse);
  });

  test('Kül ayarlarının varsayılanları', () async {
    final store = AppSettingsStore();
    expect(await store.kulVoiceName(), isNull);
    expect(await store.kulVoicePitch(), 0.95);
    expect(await store.kulBuddyPosition(), isNull);
  });

  test('Kül sesi ve tonu kaydedilip okunur', () async {
    final store = AppSettingsStore();
    await store.setKulVoiceName('tr-tr-x-ama-local');
    await store.setKulVoicePitch(0.8);
    expect(await store.kulVoiceName(), 'tr-tr-x-ama-local');
    expect(await store.kulVoicePitch(), 0.8);

    await store.setKulVoiceName(null);
    expect(await store.kulVoiceName(), isNull);
  });

  test('ses tonu 0,7–1,3 arasına kırpılır', () async {
    final store = AppSettingsStore();
    await store.setKulVoicePitch(2);
    expect(await store.kulVoicePitch(), 1.3);
    SharedPreferences.setMockInitialValues({'kul_voice_pitch': 0.1});
    expect(await store.kulVoicePitch(), 0.7);
  });

  test('Kül konumu kaydedilir, okunur ve silinir', () async {
    final store = AppSettingsStore();
    await store.setKulBuddyPosition(
      const KulBuddyPosition(onLeft: true, ratio: 0.4),
    );
    final saved = await store.kulBuddyPosition();
    expect(saved?.onLeft, isTrue);
    expect(saved?.ratio, 0.4);

    await store.clearKulBuddyPosition();
    expect(await store.kulBuddyPosition(), isNull);
  });

  test('bozuk konum kaydı yok sayılır', () async {
    for (final broken in [
      '{bozuk',
      '[]',
      '{"side":"up","ratio":0.5}',
      '{"side":"left"}',
    ]) {
      SharedPreferences.setMockInitialValues({'kul_buddy_position': broken});
      expect(await AppSettingsStore().kulBuddyPosition(), isNull);
    }
  });
}
