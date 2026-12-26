import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/widgets/risk_score_ring.dart';

const _ring = Center(child: RiskScoreRing(score: 88, level: RiskLevel.high));

void main() {
  testWidgets('animasyon sonunda ortada puan yazar', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: _ring));
    expect(find.text('0'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('88'), findsOneWidget);
    expect(find.text('/100'), findsOneWidget);
    expect(find.bySemanticsLabel('Risk puanı 88 / 100'), findsOneWidget);
  });

  testWidgets('animasyonlar kapalıyken ilk karede son değerdedir', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: _ring,
        ),
      ),
    );

    expect(find.text('88'), findsOneWidget);
  });
}
