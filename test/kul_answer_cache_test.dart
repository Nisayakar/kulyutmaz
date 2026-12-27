import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/kul_answer_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_kul_answers.dart';

void main() {
  test('kaydedilen cevaplar aynı değerlerle geri okunur', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = KulAnswerCache();
    final answers = buildTestKulAnswers();

    await cache.save(answers);
    final loaded = await cache.load();

    expect(
      loaded?.map((answer) => answer.toJson()).toList(),
      answers.map((answer) => answer.toJson()).toList(),
    );
  });

  test('kayıt yokken null döner', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await KulAnswerCache().load(), isNull);
  });

  test('bozuk JSON silinir ve null döner', () async {
    SharedPreferences.setMockInitialValues({'kul_answers_cache': '{bozuk'});

    expect(await KulAnswerCache().load(), isNull);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('kul_answers_cache'), isFalse);
  });
}
