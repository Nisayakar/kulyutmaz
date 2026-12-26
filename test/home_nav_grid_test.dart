import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/widgets/home_nav_tile.dart';

Future<List<int>> _pumpGrid(WidgetTester tester, int count) async {
  final taps = <int>[];
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: HomeNavGrid(
            tiles: [
              for (var i = 0; i < count; i++)
                HomeNavTile(
                  icon: Icons.rule,
                  title: 'Kutu $i',
                  subtitle: 'Alt yazı',
                  onTap: () => taps.add(i),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  return taps;
}

List<Rect> _tiles(WidgetTester tester) => [
  for (var i = 0; i < find.byType(HomeNavTile).evaluate().length; i++)
    tester.getRect(find.byType(HomeNavTile).at(i)),
];

void main() {
  testWidgets('6 kutu üç satıra dizilir', (tester) async {
    await _pumpGrid(tester, 6);
    final tiles = _tiles(tester);

    expect(tiles.map((tile) => tile.top).toSet(), hasLength(3));
    for (var i = 0; i < 6; i += 2) {
      expect(tiles[i].top, tiles[i + 1].top);
      expect(tiles[i].height, tiles[i + 1].height);
    }
  });

  testWidgets('3 kutuda sonuncusu tam genişliktedir', (tester) async {
    await _pumpGrid(tester, 3);
    final tiles = _tiles(tester);

    expect(tiles.map((tile) => tile.top).toSet(), hasLength(2));
    expect(tiles[2].width, 360);
    expect(tiles[0].width, lessThan(180));
  });

  testWidgets('kutuya dokununca onTap çağrılır', (tester) async {
    final taps = await _pumpGrid(tester, 3);

    await tester.tap(find.text('Kutu 1'));

    expect(taps, [1]);
  });
}
