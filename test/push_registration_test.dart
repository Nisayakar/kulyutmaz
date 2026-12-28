import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/notification_provider.dart';
import 'package:kulyutmaz/providers/push_provider.dart';
import 'package:kulyutmaz/providers/settings_provider.dart';
import 'package:kulyutmaz/providers/sms_protection_provider.dart';
import 'package:kulyutmaz/services/push_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_auth_repository.dart';
import 'helpers/fake_push.dart';

void main() {
  late List<String> calls;
  late FakePushRepository repository;
  late FakePushService service;
  late FakeNotificationService notifier;
  final store = PushStore();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls = [];
    repository = FakePushRepository(calls);
    service = FakePushService(calls);
    notifier = FakeNotificationService();
  });

  /// Oturum, ayar ve kayıt adımları sırayla tamamlansın.
  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<ProviderContainer> start({bool withPush = true}) async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        pushRepositoryProvider.overrideWithValue(repository),
        riskNotificationServiceProvider.overrideWithValue(notifier),
        if (withPush) pushServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    container.listen(pushRegistrationProvider, (_, _) {});
    await settle();
    return container;
  }

  test('push servisi yokken hiçbir şey yapılmaz', () async {
    await start(withPush: false);

    expect(calls, isEmpty);
    expect(await store.userId(), isNull);
  });

  test('token kaydedilir ve yenilenince yeniden kaydedilir', () async {
    await start();

    expect(calls, ['register token-1']);
    expect(await store.userId(), 'u1');
    expect(await store.token(), 'token-1');

    service.tokens.add('token-2');
    await settle();

    expect(calls.last, 'register token-2');
    expect(await store.token(), 'token-2');
  });

  test('ayar kapatılınca token silinir ve kayıt temizlenir', () async {
    final container = await start();

    await container.read(accountNotificationsProvider.notifier).set(false);
    await settle();

    expect(calls.last, 'unregister token-1');
    expect(await store.userId(), isNull);
    expect(await store.token(), isNull);
  });

  test('kayıt hatası provider hatasına dönüşmez', () async {
    repository.error = const AppException(AppStrings.noInternet);

    final container = await start();

    expect(() => container.read(pushRegistrationProvider), returnsNormally);
    expect(await store.token(), isNull);
  });

  test('ön planda gelen mesaj gösterilir', () async {
    await start();

    service.messages.add({
      'notification_id': 'n1',
      'user_id': 'u1',
      'title': 'Başlık',
      'body': 'Metin',
    });
    await settle();

    expect(notifier.shown, [('n1', 'Başlık', 'Metin')]);
  });
}
