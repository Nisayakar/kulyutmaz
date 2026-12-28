import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/push_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('kaydedilen değerler okunur ve temizlenir', () async {
    final store = PushStore();
    expect(await store.userId(), isNull);
    expect(await store.token(), isNull);

    await store.setUserId('u1');
    await store.setToken('token-1');
    expect(await store.userId(), 'u1');
    expect(await store.token(), 'token-1');

    await store.clear();
    expect(await store.userId(), isNull);
    expect(await store.token(), isNull);
  });
}
