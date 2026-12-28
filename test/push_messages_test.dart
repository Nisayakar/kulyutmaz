import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/app_settings_store.dart';
import 'package:kulyutmaz/services/push_messages.dart';
import 'package:kulyutmaz/services/push_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_push.dart';

const _data = {
  'notification_id': 'n1',
  'user_id': 'u1',
  'type': 'report_result',
  'title': 'İhbarın doğrulandı',
  'body': 'Teşekkürler.',
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  PushMessage? toShow(
    Map<String, dynamic> data, {
    String? userId = 'u1',
    bool enabled = true,
  }) => pushMessageToShow(
    data,
    currentUserId: userId,
    notificationsEnabled: enabled,
  );

  test('doğru kullanıcı ve açık ayarla mesaj döner', () {
    final message = toShow(_data)!;

    expect(message.id, 'n1');
    expect(message.title, 'İhbarın doğrulandı');
    expect(message.body, 'Teşekkürler.');
  });

  test('gösterilmeyecek durumlarda null döner', () {
    expect(toShow(_data, enabled: false), isNull);
    expect(toShow(_data, userId: 'u2'), isNull);
    expect(toShow(_data, userId: null), isNull);
    expect(toShow({..._data, 'notification_id': ''}), isNull);
    expect(toShow({..._data, 'title': ''}), isNull);
    expect(toShow({..._data, 'body': ''}), isNull);
    expect(toShow({..._data, 'body': 5}), isNull);
  });

  test('handlePushData yalnızca bu hesabın mesajını gösterir', () async {
    final notifier = FakeNotificationService();
    final store = PushStore();
    await store.setUserId('u1');
    Future<void> handle(Map<String, dynamic> data) => handlePushData(
      data,
      store: store,
      settings: AppSettingsStore(),
      notifier: notifier,
    );

    await handle({..._data, 'user_id': 'u2'});
    expect(notifier.shown, isEmpty);

    await handle(_data);
    expect(notifier.shown, [('n1', 'İhbarın doğrulandı', 'Teşekkürler.')]);
  });
}
