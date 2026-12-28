import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/providers/game_provider.dart';
import 'package:kulyutmaz/services/game_fakes_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_game_repository.dart';

ProviderContainer _container(FakeGameRepository repository) {
  final container = ProviderContainer(
    overrides: [gameRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  // autoDispose sağlayıcı test boyunca ayakta kalsın.
  container.listen(gameFakesProvider, (_, _) {});
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('başarılı indirme önbelleğe yazar', () async {
    await _container(FakeGameRepository()).read(gameFakesProvider.future);

    expect(await GameFakesCache().load(), hasLength(6));
  });

  test('internet yokken önbellek döner', () async {
    final repository = FakeGameRepository();
    final container = _container(repository);
    await container.read(gameFakesProvider.future);

    repository.online = false;
    container.invalidate(gameFakesProvider);
    final cached = await container.read(gameFakesProvider.future);

    expect(cached, hasLength(6));
    expect(cached.first.domain, 'turkiye-gov.tr');
  });

  test('önbellek yokken hata fırlatılır', () async {
    final container = _container(FakeGameRepository()..online = false);

    await expectLater(
      container.read(gameFakesProvider.future),
      throwsA(anything),
    );
  });

  test('bozuk önbellek silinir', () async {
    SharedPreferences.setMockInitialValues({'game_fakes_cache': '{bozuk'});

    expect(await GameFakesCache().load(), isNull);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('game_fakes_cache'), isFalse);
  });
}
