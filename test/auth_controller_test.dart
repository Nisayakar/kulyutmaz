import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_result.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/push_provider.dart';
import 'package:kulyutmaz/services/analysis_history_store.dart';
import 'package:kulyutmaz/services/push_store.dart';
import 'package:kulyutmaz/services/role_cache_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_auth_repository.dart';
import 'helpers/fake_push.dart';

void main() {
  late FakeAuthRepository repository;
  late FakePushRepository pushRepository;
  late FakePushService pushService;
  late List<String> calls;
  late ProviderContainer container;
  final roles = RoleCacheStore();
  final history = AnalysisHistoryStore();
  final pushStore = PushStore();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await roles.save('u1', const RoleState(role: AppRole.user, isActive: true));
    await history.add(
      AnalysisRecord(
        id: '1',
        text: 'mesaj',
        analyzedAt: DateTime(2026),
        source: AnalysisSource.manual,
        result: const AnalysisResult(
          score: 0,
          level: RiskLevel.low,
          hits: [],
          brandId: null,
          categoryId: null,
          linkHosts: [],
          ruleSetVersion: 1,
        ),
      ),
    );
    calls = [];
    repository = FakeAuthRepository()..onSignOut = () => calls.add('signOut');
    pushRepository = FakePushRepository(calls);
    pushService = FakePushService(calls);
    await pushStore.setUserId('u1');
    await pushStore.setToken('token-1');
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        pushRepositoryProvider.overrideWithValue(pushRepository),
        pushServiceProvider.overrideWithValue(pushService),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<bool> signOut() =>
      container.read(authControllerProvider.notifier).signOut();

  test('çıkış başarılı olunca rol kaydı silinir', () async {
    expect(await signOut(), isTrue);
    expect(await roles.load('u1'), isNull);
  });

  test('internetsiz çıkışta veriler silinir, hata kalmaz', () async {
    repository.signOutError = const AppException(AppStrings.noInternet);

    expect(await signOut(), isTrue);
    expect(container.read(authControllerProvider).hasError, isFalse);
    expect(await roles.load('u1'), isNull);
    expect(await history.loadAll(), isEmpty);
  });

  test('internet dışı hatada sonuç başarısızdır', () async {
    repository
      ..signOutError = const AppException(AppStrings.genericError)
      ..signOutRemovesSession = false;

    expect(await signOut(), isFalse);
    expect(container.read(authControllerProvider).hasError, isTrue);
    expect(await roles.load('u1'), isNotNull);
    expect(await history.loadAll(), hasLength(1));
  });

  test('çıkışta önce token silinir, sonra cihaz temizlenir', () async {
    expect(await signOut(), isTrue);

    expect(calls, ['unregister token-1', 'signOut', 'deleteToken']);
    expect(await pushStore.userId(), isNull);
    expect(await pushStore.token(), isNull);
  });

  test('token sunucudan silinemese de çıkış başarılıdır', () async {
    pushRepository.error = const AppException(AppStrings.noInternet);
    pushService.deleteError = Exception('çevrimdışı');

    expect(await signOut(), isTrue);
    expect(container.read(authControllerProvider).hasError, isFalse);
    expect(await pushStore.userId(), isNull);
  });
}
