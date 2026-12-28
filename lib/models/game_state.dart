import '../core/constants/game_constants.dart';

enum GamePhase { ready, playing, paused, explaining, over }

/// Ekranda düşen bir adres.
class FallingDomain {
  const FallingDomain({
    required this.key,
    required this.domain,
    required this.isFake,
    required this.trick,
    required this.explanation,
    required this.x,
    required this.y,
  });

  /// Ekranda kimlik (artan sayı).
  final int key;
  final String domain;
  final bool isFake;

  /// Sahteyse büyüteçte kırmızı gösterilen kısım.
  final String? trick;

  /// Açıklama kartı metni.
  final String explanation;

  /// Alan genişliğine oranla yatay konum (0–1).
  final double x;

  /// Üst kenardan mantıksal piksel.
  final double y;

  FallingDomain copyWith({double? y}) => FallingDomain(
    key: key,
    domain: domain,
    isFake: isFake,
    trick: trick,
    explanation: explanation,
    x: x,
    y: y ?? this.y,
  );
}

/// Kaçan sahte adres veya dokunulan gerçek adres.
class GameMistake {
  const GameMistake({
    required this.domain,
    required this.wasFake,
    required this.explanation,
    this.trick,
  });

  final String domain;
  final bool wasFake;
  final String explanation;

  /// Sahte adreste vurgulanacak kısım.
  final String? trick;
}

class GameState {
  const GameState({
    this.phase = GamePhase.ready,
    this.lives = GameConstants.startLives,
    this.score = 0,
    this.night = 1,
    this.magnifiers = GameConstants.startMagnifiers,
    this.spawned = 0,
    this.items = const [],
    this.magnifierLeft = Duration.zero,
    this.currentMistake,
    this.mistakes = const [],
    this.bestScore = 0,
    this.isNewRecord = false,
    this.elapsed = Duration.zero,
    this.sinceSpawn = Duration.zero,
    this.happyUntil = Duration.zero,
    this.nightBannerUntil = Duration.zero,
    this.nextKey = 0,
  });

  final GamePhase phase;
  final int lives;
  final int score;
  final int night;
  final int magnifiers;
  final int spawned;
  final List<FallingDomain> items;

  /// Sıfırsa büyüteç kapalı.
  final Duration magnifierLeft;

  /// Açıklama kartında gösterilen hata.
  final GameMistake? currentMistake;

  /// Oyun boyunca yapılan hatalar; sonuç ekranı için.
  final List<GameMistake> mistakes;

  /// Oyun başında okunan en yüksek puan.
  final int bestScore;
  final bool isNewRecord;

  /// Yalnızca oynanırken ilerleyen oyun süresi.
  final Duration elapsed;

  /// Son üretimden beri geçen süre (yavaşlamayla çarpılmış).
  final Duration sinceSpawn;

  /// `elapsed` bundan küçükse Kül sevinir.
  final Duration happyUntil;

  /// `elapsed` bundan küçükse gece bandı görünür.
  final Duration nightBannerUntil;
  final int nextKey;

  bool get isMagnifierOn => magnifierLeft > Duration.zero;

  GameState copyWith({
    GamePhase? phase,
    int? lives,
    int? score,
    int? night,
    int? magnifiers,
    int? spawned,
    List<FallingDomain>? items,
    Duration? magnifierLeft,
    GameMistake? Function()? currentMistake,
    List<GameMistake>? mistakes,
    int? bestScore,
    bool? isNewRecord,
    Duration? elapsed,
    Duration? sinceSpawn,
    Duration? happyUntil,
    Duration? nightBannerUntil,
    int? nextKey,
  }) => GameState(
    phase: phase ?? this.phase,
    lives: lives ?? this.lives,
    score: score ?? this.score,
    night: night ?? this.night,
    magnifiers: magnifiers ?? this.magnifiers,
    spawned: spawned ?? this.spawned,
    items: items ?? this.items,
    magnifierLeft: magnifierLeft ?? this.magnifierLeft,
    currentMistake: currentMistake == null
        ? this.currentMistake
        : currentMistake(),
    mistakes: mistakes ?? this.mistakes,
    bestScore: bestScore ?? this.bestScore,
    isNewRecord: isNewRecord ?? this.isNewRecord,
    elapsed: elapsed ?? this.elapsed,
    sinceSpawn: sinceSpawn ?? this.sinceSpawn,
    happyUntil: happyUntil ?? this.happyUntil,
    nightBannerUntil: nightBannerUntil ?? this.nightBannerUntil,
    nextKey: nextKey ?? this.nextKey,
  );
}
