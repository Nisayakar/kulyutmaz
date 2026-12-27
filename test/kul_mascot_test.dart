import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/core/theme/motion.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Center(child: child),
);

void main() {
  const labels = {
    KulMood.calm: 'Kül sakin',
    KulMood.scan: 'Kül mesajı inceliyor',
    KulMood.alert: 'Kül şüphelendi',
    KulMood.alarm: 'Kül alarm veriyor',
    KulMood.happy: 'Kül mutlu',
    KulMood.sleepy: 'Kül uyuyor',
  };

  for (final mood in KulMood.values) {
    testWidgets('${mood.name} çizilir ve anlam etiketi taşır', (tester) async {
      await tester.pumpWidget(_app(KulMascot(mood: mood)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(labels[mood]!), findsOneWidget);
    });

    testWidgets('${mood.name} hareketliyken hatasız çizilir', (tester) async {
      Motion.debugDisableLoops = false;
      addTearDown(() => Motion.debugDisableLoops = true);
      await tester.pumpWidget(_app(KulMascot(mood: mood)));
      // Göz kırpma aralığını da kapsar.
      await tester.pump(const Duration(milliseconds: 4300));
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('koyu temada altı ruh hâli de hatasız çizilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Wrap(
          children: [for (final mood in KulMood.values) KulMascot(mood: mood)],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(KulMascot), findsNWidgets(KulMood.values.length));
  });

  testWidgets('verilen anlam etiketi kullanılır', (tester) async {
    await tester.pumpWidget(
      _app(const KulMascot(mood: KulMood.calm, semanticLabel: 'Koruma açık')),
    );

    expect(find.bySemanticsLabel('Koruma açık'), findsOneWidget);
    expect(find.bySemanticsLabel('Kül sakin'), findsNothing);
  });

  testWidgets('döngüler kapalıyken animasyon çalışmaz', (tester) async {
    await tester.pumpWidget(_app(const KulMascot(mood: KulMood.alarm)));
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('animasyonlar kaldırılmışsa hareket etmez', (tester) async {
    Motion.debugDisableLoops = false;
    addTearDown(() => Motion.debugDisableLoops = true);
    await tester.pumpWidget(
      _app(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: KulMascot(mood: KulMood.calm),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('konuşurken gaga hareket eder ve etiket değişir', (tester) async {
    Motion.debugDisableLoops = false;
    addTearDown(() => Motion.debugDisableLoops = true);
    await tester.pumpWidget(
      _app(const KulMascot(mood: KulMood.happy, speaking: true)),
    );
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 160));

    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('Kül konuşuyor'), findsOneWidget);

    await tester.pumpWidget(_app(const KulMascot(mood: KulMood.happy)));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('Kül mutlu'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sallama bitince onWaveEnd çağrılır, yeniden sallayabilir', (
    tester,
  ) async {
    Motion.debugDisableLoops = false;
    addTearDown(() => Motion.debugDisableLoops = true);
    var ended = 0;
    Widget mascot(bool waving) => _app(
      KulMascot(mood: KulMood.happy, waving: waving, onWaveEnd: () => ended++),
    );

    await tester.pumpWidget(mascot(true));
    await tester.pump(const Duration(milliseconds: 450));
    expect(ended, 0);
    await tester.pump(const Duration(milliseconds: 500));
    expect(ended, 1);

    await tester.pumpWidget(mascot(false));
    await tester.pumpWidget(mascot(true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 950));
    expect(ended, 2);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('hareketler kapalıyken konuşma ve sallama duruktur', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const KulMascot(mood: KulMood.calm, speaking: true, waving: true)),
    );
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });
}
