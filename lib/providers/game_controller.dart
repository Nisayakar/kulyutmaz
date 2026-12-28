import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../core/constants/game_constants.dart';
import '../models/game_deck.dart';
import '../models/game_state.dart';
import 'game_provider.dart';

/// Oyun motoru. Zaman `tick` ile dışarıdan ilerletilir.
class GameController extends Notifier<GameState> {
  GameDeck? _deck;
  late Random _random;
  final _recent = <String>[];
  double _fieldHeight = 640;

  @override
  GameState build() {
    _random = ref.watch(gameRandomProvider);
    return const GameState();
  }

  void prepare(GameDeck deck, int bestScore) {
    _deck = deck;
    state = GameState(bestScore: bestScore);
  }

  void setFieldHeight(double height) => _fieldHeight = height;

  void start() {
    if (_deck == null) return;
    if (state.phase != GamePhase.ready && state.phase != GamePhase.over) return;
    _recent.clear();
    state = GameState(
      phase: GamePhase.playing,
      bestScore: state.bestScore,
      sinceSpawn: GameConstants.startInterval - GameConstants.firstSpawnDelay,
    );
  }

  void tick(Duration dt) {
    if (state.phase != GamePhase.playing) return;
    final frame = dt > GameConstants.maxFrame ? GameConstants.maxFrame : dt;
    final slow = state.isMagnifierOn ? GameConstants.magnifierSlowFactor : 1.0;
    final magnifierLeft = state.magnifierLeft - frame;
    final speed = min(
      GameConstants.maxSpeed,
      GameConstants.startSpeed + GameConstants.speedStep * state.spawned,
    );
    final distance =
        speed * slow * frame.inMicroseconds / Duration.microsecondsPerSecond;

    final items = <FallingDomain>[];
    FallingDomain? escaped;
    for (final item in state.items) {
      final moved = item.copyWith(y: item.y + distance);
      if (moved.y <= _fieldHeight - GameConstants.groundOffset) {
        items.add(moved);
      } else if (!moved.isFake) {
        // Gerçek adresin geçmesi doğru davranıştır.
        continue;
      } else if (escaped == null) {
        escaped = moved;
      } else {
        // Aynı karede kaçan ikinci sahte adres sonraki karede işlenir.
        items.add(moved);
      }
    }

    final next = state.copyWith(
      elapsed: state.elapsed + frame,
      magnifierLeft: magnifierLeft.isNegative ? Duration.zero : magnifierLeft,
      items: items,
      sinceSpawn: state.sinceSpawn + frame * slow,
    );
    if (escaped != null) {
      state = _withMistake(next, escaped);
      return;
    }
    state = _spawnIfDue(next);
  }

  void tap(int key) {
    if (state.phase != GamePhase.playing) return;
    final item = state.items.where((item) => item.key == key).firstOrNull;
    if (item == null) return;
    final next = state.copyWith(
      items: [
        for (final other in state.items)
          if (other.key != key) other,
      ],
    );
    state = item.isFake
        ? next.copyWith(
            score: next.score + GameConstants.catchPoints,
            happyUntil: next.elapsed + GameConstants.happyDuration,
          )
        : _withMistake(next, item);
  }

  void useMagnifier() {
    if (state.phase != GamePhase.playing) return;
    if (state.magnifiers <= 0 || state.isMagnifierOn) return;
    state = state.copyWith(
      magnifiers: state.magnifiers - 1,
      magnifierLeft: GameConstants.magnifierDuration,
    );
  }

  void resumeAfterExplanation() {
    if (state.phase != GamePhase.explaining) return;
    if (state.lives <= 0) {
      _finish();
      return;
    }
    state = state.copyWith(
      phase: GamePhase.playing,
      currentMistake: () => null,
    );
  }

  void pause() {
    if (state.phase != GamePhase.playing) return;
    state = state.copyWith(phase: GamePhase.paused);
  }

  void resume() {
    if (state.phase != GamePhase.paused) return;
    state = state.copyWith(phase: GamePhase.playing);
  }

  GameState _withMistake(GameState current, FallingDomain item) {
    final mistake = GameMistake(
      domain: item.domain,
      wasFake: item.isFake,
      explanation: item.explanation,
      trick: item.trick,
    );
    return current.copyWith(
      phase: GamePhase.explaining,
      lives: current.lives - 1,
      currentMistake: () => mistake,
      mistakes: [...current.mistakes, mistake],
    );
  }

  GameState _spawnIfDue(GameState current) {
    final shortened =
        GameConstants.startInterval -
        GameConstants.intervalStep * current.spawned;
    final interval = shortened < GameConstants.minInterval
        ? GameConstants.minInterval
        : shortened;
    if (current.sinceSpawn < interval ||
        current.items.length >= GameConstants.maxItems) {
      return current;
    }
    final spawned = current.spawned + 1;
    final isNewNight = spawned % GameConstants.spawnsPerNight == 0;
    return current.copyWith(
      items: [...current.items, _newItem(current.nextKey)],
      spawned: spawned,
      nextKey: current.nextKey + 1,
      sinceSpawn: Duration.zero,
      night: isNewNight ? current.night + 1 : null,
      magnifiers: isNewNight
          ? min(GameConstants.maxMagnifiers, current.magnifiers + 1)
          : null,
      nightBannerUntil: isNewNight
          ? current.elapsed + GameConstants.nightBannerDuration
          : null,
    );
  }

  FallingDomain _newItem(int key) {
    final deck = _deck!;
    final isFake = _random.nextDouble() < GameConstants.fakeProbability;
    if (isFake) {
      final fake = _pick(deck.fakes, (fake) => fake.domain);
      return FallingDomain(
        key: key,
        domain: fake.domain,
        isFake: true,
        trick: fake.trick,
        explanation: fake.reason,
        x: _random.nextDouble(),
        y: GameConstants.spawnY,
      );
    }
    final domain = _pick(deck.realDomains, (domain) => domain);
    final brand = deck.brandOfReal[domain];
    return FallingDomain(
      key: key,
      domain: domain,
      isFake: false,
      trick: null,
      explanation: brand == null
          ? AppStrings.gameRealExplanationUnknown
          : AppStrings.gameRealExplanation(brand),
      x: _random.nextDouble(),
      y: GameConstants.spawnY,
    );
  }

  /// Son adresler arasında olmayanı seçmeye çalışır.
  T _pick<T>(List<T> pool, String Function(T item) domainOf) {
    var picked = pool[_random.nextInt(pool.length)];
    for (
      var attempt = 1;
      attempt < GameConstants.pickAttempts &&
          _recent.contains(domainOf(picked));
      attempt++
    ) {
      picked = pool[_random.nextInt(pool.length)];
    }
    _recent.add(domainOf(picked));
    if (_recent.length > GameConstants.recentDomainCount) _recent.removeAt(0);
    return picked;
  }

  void _finish() {
    final score = state.score;
    final isNewRecord = score > state.bestScore && score > 0;
    state = state.copyWith(
      phase: GamePhase.over,
      currentMistake: () => null,
      isNewRecord: isNewRecord,
      bestScore: isNewRecord ? score : null,
    );
    if (isNewRecord) unawaited(_saveRecord(score));
  }

  Future<void> _saveRecord(int score) async {
    try {
      await ref.read(gameScoreStoreProvider).saveBestScore(score);
      if (ref.mounted) ref.invalidate(gameBestScoreProvider);
    } catch (error) {
      debugPrint('En yüksek puan saklanamadı: $error');
    }
  }
}
