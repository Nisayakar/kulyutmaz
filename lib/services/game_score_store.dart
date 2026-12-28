import 'package:shared_preferences/shared_preferences.dart';

/// En yüksek oyun puanı; yalnızca cihazda tutulur.
class GameScoreStore {
  static const _key = 'game_best_score';

  Future<int> bestScore() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt(_key) ?? 0;
  }

  /// Yalnızca mevcut değerden büyükse yazar.
  Future<void> saveBestScore(int score) async {
    final preferences = await SharedPreferences.getInstance();
    if (score <= (preferences.getInt(_key) ?? 0)) return;
    await preferences.setInt(_key, score);
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
