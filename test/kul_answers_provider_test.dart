import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/models/kul_answer.dart';
import 'package:kulyutmaz/models/kul_answer_input.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/repositories/kul_answer_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_kul_answers.dart';

class _FakeRepository implements KulAnswerRepository {
  bool online = true;

  @override
  Future<List<KulAnswer>> fetchActive() async {
    if (!online) throw const AppException('İnternet bağlantısı yok.');
    return buildFullKulAnswers();
  }

  @override
  Future<List<KulAnswer>> fetchAll() => fetchActive();

  @override
  Future<KulAnswer?> fetchById(int id) async => null;

  @override
  Future<void> save(KulAnswerInput input, {int? id}) async {}

  @override
  Future<void> delete(int id) async {}
}

ProviderContainer _container(_FakeRepository repository) {
  final container = ProviderContainer(
    overrides: [kulAnswerRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  // autoDispose sağlayıcı test boyunca ayakta kalsın.
  container.listen(kulAnswersProvider, (_, _) {});
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('internet kesilince son indirilen 37 cevap döner', () async {
    final repository = _FakeRepository();
    final container = _container(repository);
    final downloaded = await container.read(kulAnswersProvider.future);

    repository.online = false;
    container.invalidate(kulAnswersProvider);
    final cached = await container.read(kulAnswersProvider.future);

    expect(cached, hasLength(37));
    expect(
      cached.map((answer) => answer.toJson()).toList(),
      downloaded.map((answer) => answer.toJson()).toList(),
    );
  });

  test('önbellek yokken hata fırlatılır', () async {
    final container = _container(_FakeRepository()..online = false);

    await expectLater(
      container.read(kulAnswersProvider.future),
      throwsA(anything),
    );
    expect(container.read(kulAnswersProvider).hasError, isTrue);
  });
}
