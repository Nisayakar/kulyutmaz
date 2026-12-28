import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/services/role_cache_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const state = RoleState(role: AppRole.familyViewer, isActive: false);
  final store = RoleCacheStore();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('kaydedilen rol ve aktiflik bilgisi geri okunur', () async {
    await store.save('u1', state);

    final loaded = await store.load('u1');

    expect(loaded?.role, AppRole.familyViewer);
    expect(loaded?.isActive, isFalse);
  });

  test('başka kullanıcının kaydı verilmez', () async {
    await store.save('u1', state);

    expect(await store.load('u2'), isNull);
  });

  test('bilinmeyen rol kodu yok sayılır', () async {
    SharedPreferences.setMockInitialValues({
      'role_cache_user_id': 'u1',
      'role_cache_code': 'owner',
      'role_cache_active': true,
    });

    expect(await store.load('u1'), isNull);
  });

  test('rolü olmayan durum kaydı siler', () async {
    await store.save('u1', state);
    await store.save('u1', const RoleState(role: null, isActive: false));

    expect(await store.load('u1'), isNull);
  });

  test('clear sonrası kayıt yoktur', () async {
    await store.save('u1', state);
    await store.clear();

    expect(await store.load('u1'), isNull);
  });
}
