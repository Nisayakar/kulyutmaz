import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/game_deck.dart';
import 'package:kulyutmaz/models/game_state.dart';
import 'package:kulyutmaz/providers/game_provider.dart';
import 'package:kulyutmaz/screens/game/game_domain_chip.dart';
import 'package:kulyutmaz/screens/game/game_hud.dart';
import 'package:kulyutmaz/screens/game/game_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_game_deck.dart';

class _FixedKind implements Random {
  bool fake = true;
  final _random = Random(1);

  @override
  double nextDouble() => fake ? 0.1 : 0.9;

  @override
  int nextInt(int max) => _random.nextInt(max);

  @override
  bool nextBool() => _random.nextBool();
}

late _FixedKind _random;

Future<void> _pump(WidgetTester tester, {GameDeck? deck}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _random = _FixedKind();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gameDeckProvider.overrideWith(
          (ref) async => deck ?? buildTestGameDeck(),
        ),
        gameRandomProvider.overrideWithValue(_random),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const GameScreen(basePath: '/home'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

GameState _state(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(GameScreen)),
).read(gameControllerProvider);

/// Oyun çalışırken `pumpAndSettle` bitmez; kare kare ilerlenir.
Future<void> _until(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 2000 && !done(); i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(done(), isTrue);
}

Future<void> _start(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.gameStart));
  await tester.pump();
}

/// İlk adres görünür alana inene kadar bekler.
Future<void> _waitForChip(WidgetTester tester) => _until(
  tester,
  () => _state(tester).items.isNotEmpty && _state(tester).items.first.y > 80,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('başlangıç kartı ve başlayınca üst çubuk', (tester) async {
    await _pump(tester);
    expect(find.text(AppStrings.gameTitle), findsOneWidget);
    expect(find.text(AppStrings.gameNight(1)), findsNothing);

    await _start(tester);

    expect(find.text(AppStrings.gameNight(1)), findsOneWidget);
    expect(find.byKey(const Key('gameScore')), findsOneWidget);
    expect(find.text(AppStrings.gameGreeting), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('yeni adres üst çubuğun alt kenarının altında doğar', (
    tester,
  ) async {
    await _pump(tester);
    await _start(tester);
    await _until(tester, () => _state(tester).items.isNotEmpty);

    expect(_state(tester).items.single.y, 0);
    expect(
      tester.getTopLeft(find.byType(GameDomainChip)).dy,
      tester.getBottomLeft(find.byType(GameHud)).dy + 8,
    );
  });

  testWidgets('sahte adrese dokununca puan artar', (tester) async {
    await _pump(tester);
    await _start(tester);
    await _waitForChip(tester);

    await tester.tap(find.byType(GameDomainChip).first);
    await tester.pump();

    expect(_state(tester).score, 10);
    expect(find.text('+10'), findsOneWidget);
    expect(find.text(AppStrings.gameCaught), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('+10'), findsNothing);
  });

  testWidgets('gerçek adrese dokununca açıklama kartı çıkar', (tester) async {
    await _pump(tester);
    _random.fake = false;
    await _start(tester);
    await _waitForChip(tester);

    await tester.tap(find.byType(GameDomainChip).first);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.gameRealTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.gameContinue));
    await tester.pump();

    expect(_state(tester).phase, GamePhase.playing);
    expect(find.text(AppStrings.gameRealTitle), findsNothing);
  });

  testWidgets('can bitince sonuç ekranı ve tekrar oyna', (tester) async {
    await _pump(tester);
    await _start(tester);

    for (var life = 0; life < 3; life++) {
      await _until(tester, () => _state(tester).phase == GamePhase.explaining);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.gameEscapedTitle), findsOneWidget);
      await tester.tap(
        find.text(
          life < 2 ? AppStrings.gameContinue : AppStrings.gameSeeResult,
        ),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.gameOverTitle), findsOneWidget);
    expect(find.text(AppStrings.gameMissedTitle), findsOneWidget);
    expect(find.text(AppStrings.gameNewRecord), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text(AppStrings.gameReplay));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.gameReplay));
    await tester.pump();

    expect(_state(tester).phase, GamePhase.playing);
    expect(_state(tester).lives, 3);
  });

  testWidgets('büyüteç açılınca Kül ipucunu söyler', (tester) async {
    await _pump(tester);
    await _start(tester);
    await _waitForChip(tester);

    await tester.tap(find.byIcon(Icons.manage_search_rounded));
    await tester.pump();

    expect(_state(tester).isMagnifierOn, isTrue);
    expect(find.text(AppStrings.gameMagnifierSpeech), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deste oynanamazsa boş durum görünür', (tester) async {
    await _pump(
      tester,
      deck: const GameDeck(realDomains: [], brandOfReal: {}, fakes: []),
    );

    expect(find.text(AppStrings.gameUnplayable), findsOneWidget);
    expect(find.text(AppStrings.gameStart), findsNothing);
  });

  testWidgets('geri tuşu duraklatma penceresini açar', (tester) async {
    await _pump(tester);
    await _start(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.gamePauseTitle), findsOneWidget);
    expect(_state(tester).phase, GamePhase.paused);

    await tester.tap(find.text(AppStrings.gameResume));
    await tester.pump();

    expect(_state(tester).phase, GamePhase.playing);
  });

  testWidgets('uygulama arka plana geçince oyun durur', (tester) async {
    await _pump(tester);
    await _start(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();

    expect(_state(tester).phase, GamePhase.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.gamePauseTitle), findsOneWidget);
  });
}
