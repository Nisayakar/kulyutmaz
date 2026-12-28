import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/game_score_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final store = GameScoreStore();

  test('küçük puan en iyiyi düşürmez', () async {
    await store.saveBestScore(50);
    await store.saveBestScore(20);

    expect(await store.bestScore(), 50);
  });

  test('silince 0 olur', () async {
    await store.saveBestScore(50);
    await store.clear();

    expect(await store.bestScore(), 0);
  });
}
