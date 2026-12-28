import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/constants/game_constants.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/screens/game/game_home_card.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `pumpAndSettle` burada hareketler kapalıyken (`flutter_test_config`) biter.
Future<void> _pump(
  WidgetTester tester, {
  ThemeData? theme,
  int best = 0,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'game_best_score': best});
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: const [GameHomeCard(basePath: '/home')],
          ),
        ),
      ),
      GoRoute(
        path: '/home/oyun',
        builder: (context, state) => const Text('oyun ekranı'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(
        theme: theme ?? AppTheme.light,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Color? _ground(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byType(GameHomeCard),
            matching: find.byType(Material),
          )
          .first,
    )
    .color;

void main() {
  testWidgets('açık temada kart alacakaranlık renginde', (tester) async {
    await _pump(tester);

    expect(_ground(tester), const Color(0xFFFFE7D6));
    expect(tester.getSize(find.byType(GameHomeCard)).height, 120);
  });

  testWidgets('koyu temada kart gece renginde', (tester) async {
    await _pump(tester, theme: AppTheme.dark);

    expect(_ground(tester), const Color(0xFF30302E));
  });

  testWidgets('başlık, Oyna düğmesi ve büyüteçli Kül görünür', (tester) async {
    await _pump(tester);

    expect(find.text(AppStrings.gameTitle), findsOneWidget);
    expect(find.text(AppStrings.gamePlay), findsOneWidget);
    expect(tester.widget<KulMascot>(find.byType(KulMascot)).mood, KulMood.scan);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.bySemanticsLabel(AppStrings.gameCardLabel(0)), findsOneWidget);
  });

  testWidgets('Kül kartın sol yarısındadır', (tester) async {
    await _pump(tester);

    final card = tester.getRect(find.byType(GameHomeCard));
    final owl = tester.getRect(find.byType(KulMascot));

    expect(owl.right, lessThan(card.center.dx));
  });

  testWidgets('hareket kapalıyken tek mini adres tam opak ve sabit', (
    tester,
  ) async {
    await _pump(tester);
    final domain = find.text(GameConstants.cardDomains.first);
    final before = tester.getTopLeft(domain);
    for (final other in GameConstants.cardDomains.skip(1)) {
      expect(find.text(other), findsNothing);
    }

    await tester.pump(const Duration(seconds: 5));

    expect(tester.getTopLeft(domain), before);
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: domain, matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, 1);
  });

  testWidgets('en iyi puan varsa etiket görünür', (tester) async {
    await _pump(tester, best: 120);

    expect(find.text('120'), findsOneWidget);
    expect(
      find.bySemanticsLabel(AppStrings.gameCardLabel(120)),
      findsOneWidget,
    );
  });

  testWidgets('büyük yazıda kart taşmadan uzar', (tester) async {
    await _pump(tester, best: 120, textScale: 2);

    expect(tester.getSize(find.byType(GameHomeCard)).height, greaterThan(120));
    expect(tester.takeException(), isNull);
  });

  for (final target in [AppStrings.gameTitle, AppStrings.gamePlay]) {
    testWidgets('"$target" üzerine dokununca oyun açılır', (tester) async {
      await _pump(tester);

      await tester.tap(find.text(target));
      await tester.pumpAndSettle();

      expect(find.text('oyun ekranı'), findsOneWidget);
    });
  }
}
