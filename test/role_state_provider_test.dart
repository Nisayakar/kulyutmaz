import 'dart:async';

// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/core/utils/network_error.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/services/role_cache_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_auth_repository.dart';

const _offline = AppException(AppStrings.noInternet);
const _admin = RoleState(role: AppRole.admin, isActive: true);

ProviderContainer _container(FakeAuthRepository repository) {
  final container = ProviderContainer(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  container.listen(roleStateProvider, (_, _) {}, onError: (_, _) {});
  return container;
}

void main() {
  late FakeAuthRepository repository;
  final store = RoleCacheStore();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = FakeAuthRepository();
  });

  test('başarılı okuma rolü döndürür ve kaydeder', () async {
    final container = _container(repository);

    final state = await container.read(roleStateProvider.future);

    expect(state?.role, AppRole.user);
    expect((await store.load('u1'))?.role, AppRole.user);
  });

  test('internet yokken aynı kullanıcının kayıtlı rolü döner', () async {
    await store.save('u1', _admin);
    repository.roleError = _offline;
    final container = _container(repository);

    final state = await container.read(roleStateProvider.future);

    expect(state?.role, AppRole.admin);
  });

  for (final (name, savedFor, error) in [
    ('internet yok ve kayıt yok', null, _offline),
    ('kayıt başka kullanıcıya ait', 'u2', _offline),
    (
      'internet dışı hata, kayıt var',
      'u1',
      const AppException(AppStrings.genericError),
    ),
  ]) {
    test('$name: hata fırlatılır', () async {
      if (savedFor != null) await store.save(savedFor, _admin);
      repository.roleError = error;
      final container = _container(repository);

      await expectLater(
        container.read(roleStateProvider.future),
        throwsA(same(error)),
      );
    });
  }

  test('kayıtlı rolle açıldıktan 30 saniye sonra rol yeniden okunur', () {
    SharedPreferences.setMockInitialValues({
      'role_cache_user_id': 'u1',
      'role_cache_code': 'admin',
      'role_cache_active': true,
    });
    fakeAsync((async) {
      repository.roleError = _offline;
      final container = _container(repository);
      async.flushMicrotasks();
      expect(container.read(roleStateProvider).value?.role, AppRole.admin);

      repository.roleError = null;
      async.elapse(const Duration(seconds: 29));
      expect(repository.roleReads, 1);
      async.elapse(const Duration(seconds: 1));

      expect(repository.roleReads, 2);
      expect(container.read(roleStateProvider).value?.role, AppRole.user);
      // Başarılı okumadan sonra yeniden deneme durur.
      async.elapse(const Duration(minutes: 2));
      expect(repository.roleReads, 2);
    });
  });

  test('kayıt varken 3 saniyeyi aşan okuma yerine kayıtlı rol döner', () {
    SharedPreferences.setMockInitialValues({
      'role_cache_user_id': 'u1',
      'role_cache_code': 'admin',
      'role_cache_active': true,
    });
    fakeAsync((async) {
      repository.roleDelay = const Duration(seconds: 10);
      final container = _container(repository);

      async.elapse(const Duration(milliseconds: 2900));
      expect(container.read(roleStateProvider).hasValue, isFalse);
      async.elapse(const Duration(milliseconds: 100));

      expect(container.read(roleStateProvider).value?.role, AppRole.admin);
      container.dispose();
      async.elapse(const Duration(seconds: 10));
    });
  });

  test('kayıt yokken uzun süren okuma beklenir', () {
    fakeAsync((async) {
      repository.roleDelay = const Duration(seconds: 10);
      final container = _container(repository);

      async.elapse(const Duration(seconds: 9));
      expect(container.read(roleStateProvider).isLoading, isTrue);
      expect(container.read(roleStateProvider).hasError, isFalse);
      async.elapse(const Duration(seconds: 1));

      expect(container.read(roleStateProvider).value?.role, AppRole.user);
    });
  });

  test('3 saniyeyi aşan profil okuması internet hatası verir', () {
    fakeAsync((async) {
      repository.profileDelay = const Duration(seconds: 10);
      final container = _container(repository);
      container.listen(currentProfileProvider, (_, _) {}, onError: (_, _) {});

      async.elapse(const Duration(seconds: 3));

      final error = container.read(currentProfileProvider).error;
      expect(error, isA<TimeoutException>());
      expect(isNetworkError(error!), isTrue);
      container.dispose();
      async.elapse(const Duration(seconds: 10));
    });
  });

  test('profil internet hatasında 30 saniyede bir yeniden okunur', () {
    fakeAsync((async) {
      repository.profileError = _offline;
      final container = _container(repository);
      container.listen(currentProfileProvider, (_, _) {}, onError: (_, _) {});
      async.flushMicrotasks();
      expect(container.read(currentProfileProvider).error, same(_offline));

      repository.profileError = null;
      async.elapse(const Duration(seconds: 30));

      expect(repository.profileReads, 2);
      expect(
        container.read(currentProfileProvider).value?.fullName,
        'Elif Kaya',
      );
    });
  });
}
