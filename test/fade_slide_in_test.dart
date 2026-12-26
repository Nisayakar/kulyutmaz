import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/widgets/fade_slide_in.dart';

void main() {
  testWidgets('animasyon bitince çocuk tam görünür', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FadeSlideIn(index: 2, child: Text('kart'))),
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);

    await tester.pump(const Duration(milliseconds: 140));
    await tester.pumpAndSettle();

    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    expect(find.text('kart'), findsOneWidget);
  });

  testWidgets('bitmeden kaldırılınca hata oluşmaz', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FadeSlideIn(index: 5, child: Text('kart'))),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
  });
}
