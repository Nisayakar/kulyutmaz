import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/game_deck.dart';
import 'package:kulyutmaz/models/game_fake_domain.dart';
import 'package:kulyutmaz/models/game_state.dart';
import 'package:kulyutmaz/providers/game_controller.dart';
import 'package:kulyutmaz/providers/game_provider.dart';
import 'package:kulyutmaz/services/game_score_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_game_deck.dart';

/// Her çağrıda aynı türü seçtirir.
class _FixedKind implements Random {
  _FixedKind({required this.fake});

  final bool fake;
  final _random = Random(1);

  @override
  double nextDouble() => fake ? 0.1 : 0.9;

  @override
  int nextInt(int max) => _random.nextInt(max);

  @override
  bool nextBool() => _random.nextBool();
}

const _step = Duration(milliseconds: 100);

/// Yere ulaşma hiç olmasın.
const _endless = 100000.0;

/// Yalnızca ilk adresin kaçabileceği yükseklik.
const _short = 210.0;

late ProviderContainer _container;

GameController _start({
  Random? random,
  double fieldHeight = _endless,
  GameDeck? deck,
  int bestScore = 0,
}) {
  _container = ProviderContainer(
    overrides: [gameRandomProvider.overrideWithValue(random ?? Random(1))],
  );
  addTearDown(_container.dispose);
  _container.listen(gameControllerProvider, (_, _) {});
  return _container.read(gameControllerProvider.notifier)
    ..setFieldHeight(fieldHeight)
    ..prepare(deck ?? buildTestGameDeck(), bestScore)
    ..start();
}

GameState get _state => _container.read(gameControllerProvider);

void _run(GameController game, Duration duration) {
  for (var t = Duration.zero; t < duration; t += _step) {
    game.tick(_step);
  }
}

/// Koşul sağlanana kadar kare ilerletir; geçen süreyi döner.
Duration _until(
  GameController game,
  bool Function() done, {
  Duration step = _step,
}) {
  var passed = Duration.zero;
  while (!done()) {
    game.tick(step);
    passed += step;
    if (passed > const Duration(minutes: 5)) fail('Koşul sağlanmadı');
  }
  return passed;
}

/// Sıradaki adres gelene kadar ilerler ve yakalar.
void _spawnAndClear(GameController game) {
  final spawned = _state.spawned;
  _until(game, () => _state.spawned > spawned);
  for (final item in _state.items) {
    game.tap(item.key);
  }
}

/// İlk sahte adres yere ulaşana kadar ilerler.
void _letOneEscape(GameController game) =>
    _until(game, () => _state.phase == GamePhase.explaining);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('0,3 saniyede ilk adres alanın en üstünde doğar', () {
    final game = _start();
    _run(game, const Duration(milliseconds: 200));
    expect(_state.items, isEmpty);
    game.tick(_step);
    expect(_state.items, hasLength(1));
    expect(_state.items.single.y, 0);
  });

  test('aralık 1,6 saniyeden 40 ms kısalır, 0,9 saniyenin altına inmez', () {
    final game = _start(random: _FixedKind(fake: true));
    _spawnAndClear(game);
    // 40 ms'lik kısalma görülsün diye 10 ms'lik kareler.
    const frame = Duration(milliseconds: 10);
    expect(
      _until(game, () => _state.spawned == 2, step: frame),
      const Duration(milliseconds: 1560),
    );
    game.tap(_state.items.single.key);
    expect(
      _until(game, () => _state.spawned == 3, step: frame),
      const Duration(milliseconds: 1520),
    );
    for (var i = 0; i < 30; i++) {
      _spawnAndClear(game);
    }
    expect(
      _until(game, () => _state.spawned == 34, step: frame),
      const Duration(milliseconds: 900),
    );
  });

  test('hız 60 ile başlar, her adreste 1,5 artar, 120 pikseli geçmez', () {
    final game = _start(random: _FixedKind(fake: true));
    _until(game, () => _state.items.isNotEmpty);
    var y = _state.items.single.y;
    game.tick(_step);
    expect(_state.items.single.y - y, closeTo(6.15, 0.001));
    game.tap(_state.items.single.key);
    _until(game, () => _state.items.isNotEmpty);
    y = _state.items.single.y;
    game.tick(_step);
    expect(_state.items.single.y - y, closeTo(6.3, 0.001));
    game.tap(_state.items.single.key);
    for (var i = 0; i < 60; i++) {
      _spawnAndClear(game);
    }
    _until(game, () => _state.items.isNotEmpty);
    y = _state.items.single.y;
    game.tick(_step);
    expect(_state.items.single.y - y, closeTo(12, 0.001));
  });

  test('ekranda en fazla 3 adres olur', () {
    final game = _start();
    _run(game, const Duration(seconds: 30));
    expect(_state.items, hasLength(3));
    expect(_state.spawned, 3);
  });

  test('sahte adrese dokunmak 10 puan verir ve adresi kaldırır', () {
    final game = _start(random: _FixedKind(fake: true));
    _until(game, () => _state.items.isNotEmpty);
    game.tap(_state.items.single.key);
    expect(_state.score, 10);
    expect(_state.items, isEmpty);
    expect(_state.lives, 3);
    expect(_state.elapsed < _state.happyUntil, isTrue);
  });

  test('gerçek adrese dokunmak can götürür ve açıklama açar', () {
    final game = _start(random: _FixedKind(fake: false));
    _until(game, () => _state.items.isNotEmpty);
    final item = _state.items.single;
    game.tap(item.key);
    expect(_state.lives, 2);
    expect(_state.phase, GamePhase.explaining);
    expect(_state.currentMistake!.wasFake, isFalse);
    expect(
      _state.currentMistake!.explanation,
      contains(buildTestGameDeck().brandOfReal[item.domain]!),
    );
    expect(_state.mistakes, hasLength(1));
  });

  test('açıklama açıkken ve duraklamada tick etkisizdir', () {
    final game = _start();
    _until(game, () => _state.items.isNotEmpty);
    final y = _state.items.single.y;
    game.pause();
    _run(game, const Duration(seconds: 5));
    expect(_state.items.single.y, y);
    game.resume();
    game.tick(_step);
    expect(_state.items.single.y, greaterThan(y));

    final other = _start(random: _FixedKind(fake: false));
    _run(other, const Duration(seconds: 4));
    other.tap(_state.items.first.key);
    final frozen = _state.items.map((item) => item.y).toList();
    _run(other, const Duration(seconds: 5));
    expect(_state.items.map((item) => item.y).toList(), frozen);
  });

  test('sahte adres kaçınca can gider ve sebebi gösterilir', () {
    final game = _start(random: _FixedKind(fake: true), fieldHeight: _short);
    _letOneEscape(game);
    final mistake = _state.currentMistake!;
    expect(_state.lives, 2);
    expect(mistake.wasFake, isTrue);
    expect(
      mistake.explanation,
      buildTestFakes()
          .singleWhere((fake) => fake.domain == mistake.domain)
          .reason,
    );
  });

  test('gerçek adres geçince ceza yoktur', () {
    final game = _start(random: _FixedKind(fake: false), fieldHeight: _short);
    _run(game, const Duration(seconds: 20));
    expect(_state.lives, 3);
    expect(_state.score, 0);
    expect(_state.phase, GamePhase.playing);
    expect(_state.mistakes, isEmpty);
  });

  test('8 adreste gece ilerler; büyüteç en fazla 3 olur', () {
    final game = _start(random: _FixedKind(fake: true));
    for (var i = 0; i < 7; i++) {
      _spawnAndClear(game);
    }
    expect((_state.night, _state.magnifiers), (1, 1));
    _spawnAndClear(game);
    expect((_state.night, _state.magnifiers), (2, 2));
    expect(_state.elapsed < _state.nightBannerUntil, isTrue);
    for (var i = 0; i < 16; i++) {
      _spawnAndClear(game);
    }
    expect((_state.night, _state.magnifiers), (4, 3));
  });

  test('büyüteç 5 saniye sürer ve düşmeyi 0,35 katına indirir', () {
    final game = _start(random: _FixedKind(fake: true));
    _until(game, () => _state.items.isNotEmpty);
    final y = _state.items.single.y;
    game.useMagnifier();
    expect(_state.magnifiers, 0);
    game.tick(_step);
    expect(_state.items.single.y - y, closeTo(6.15 * 0.35, 0.001));
    _run(game, const Duration(milliseconds: 4800));
    expect(_state.isMagnifierOn, isTrue);
    game.tick(_step);
    expect(_state.isMagnifierOn, isFalse);
  });

  test('büyüteç yokken ya da açıkken kullanılamaz', () {
    final game = _start(random: _FixedKind(fake: true));
    game
      ..useMagnifier()
      ..useMagnifier();
    expect(_state.magnifiers, 0);
    _run(game, const Duration(seconds: 6));
    game.useMagnifier();
    expect(_state.isMagnifierOn, isFalse);
  });

  Future<void> playToEnd(GameController game, {required int catches}) async {
    for (var i = 0; i < catches; i++) {
      _spawnAndClear(game);
    }
    game.setFieldHeight(_short);
    while (_state.lives > 0) {
      _letOneEscape(game);
      if (_state.lives > 0) game.resumeAfterExplanation();
    }
    expect(_state.phase, GamePhase.explaining);
    game.resumeAfterExplanation();
    await pumpEventQueue();
  }

  test('can bitince oyun biter ve rekor kaydedilir', () async {
    final game = _start(random: _FixedKind(fake: true));
    await playToEnd(game, catches: 2);
    expect(_state.phase, GamePhase.over);
    expect(_state.isNewRecord, isTrue);
    expect(_state.bestScore, 20);
    expect(await GameScoreStore().bestScore(), 20);
  });

  test('rekor değilse kaydedilmez', () async {
    final game = _start(random: _FixedKind(fake: true), bestScore: 50);
    await playToEnd(game, catches: 1);
    expect(_state.isNewRecord, isFalse);
    expect(_state.bestScore, 50);
    expect(await GameScoreStore().bestScore(), 0);
  });

  test('yeniden başlatınca durum sıfırlanır', () async {
    final game = _start(random: _FixedKind(fake: true));
    await playToEnd(game, catches: 1);
    game.start();
    expect(_state.phase, GamePhase.playing);
    expect((_state.lives, _state.score, _state.items.length), (3, 0, 0));
    expect(_state.bestScore, 10);
  });

  test('son 5 adres tekrar gelmez', () {
    // Havuz büyük olunca 10 denemede mutlaka yeni bir adres bulunur.
    final deck = GameDeck(
      realDomains: [for (var i = 0; i < 100; i++) 'gercek$i.com'],
      brandOfReal: const {},
      fakes: [
        for (var i = 0; i < 100; i++)
          GameFakeDomain(
            id: i,
            domain: 'sahte$i.com',
            trick: 'sahte',
            reason: 'Sahte bir adres.',
            brandId: null,
            isActive: true,
          ),
      ],
    );
    final game = _start(deck: deck, random: Random(1));
    final domains = <String>[];
    var seen = 0;
    while (domains.length < 40) {
      game.tick(_step);
      if (_state.spawned > seen) {
        seen = _state.spawned;
        domains.add(_state.items.last.domain);
      }
      // Sahteler kaçmasın, gerçekler geçip gitsin.
      game.setFieldHeight(_short);
      for (final item in _state.items) {
        if (item.isFake) game.tap(item.key);
      }
    }
    for (var i = 0; i < domains.length; i++) {
      final from = i < 5 ? 0 : i - 5;
      expect(domains.sublist(from, i), isNot(contains(domains[i])));
    }
  });

  test('tek karede en fazla 100 ms sayılır', () {
    final game = _start();
    game.tick(const Duration(seconds: 10));
    expect(_state.elapsed, _step);
    expect(_state.items, isEmpty);
  });
}
