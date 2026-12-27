import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/core/theme/motion.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/screens/kul/kul_chat_panel.dart';
import 'package:kulyutmaz/screens/kul/kul_sheet_page.dart';
import 'package:kulyutmaz/screens/kul/kul_voice_mode_screen.dart';
import 'package:kulyutmaz/services/kul_voice.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_kul_ai.dart';
import 'helpers/fake_kul_voice.dart';
import 'helpers/test_kul_answers.dart';

/// Yazışma panelini açıp "Sesli konuş" ile sesli moda geçer.
Future<GoRouter> _pump(
  WidgetTester tester,
  FakeKulVoice voice, {
  String basePath = '/home',
  FakeKulAi? ai,
  bool loops = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: basePath,
    routes: [
      GoRoute(
        path: basePath,
        builder: (_, _) => const Scaffold(body: Text('sayfa: ana')),
      ),
      GoRoute(
        path: '$basePath/kul',
        pageBuilder: (_, state) =>
            KulSheetPage(key: state.pageKey, basePath: basePath),
      ),
      GoRoute(
        path: '$basePath/kul/sesli',
        builder: (_, _) => KulVoiceModeScreen(basePath: basePath),
      ),
      GoRoute(
        path: '/home/family',
        builder: (_, _) => const Scaffold(body: Text('sayfa: ailem')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        kulAnswersProvider.overrideWith((ref) async => buildTestKulAnswers()),
        kulVoiceProvider.overrideWithValue(voice),
        kulAiProvider.overrideWithValue(ai ?? FakeKulAi()),
        currentProfileProvider.overrideWith((ref) async => null),
        roleStateProvider.overrideWith(
          (ref) async => RoleState(
            role: basePath == '/home' ? AppRole.user : AppRole.familyViewer,
            isActive: true,
          ),
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  unawaited(router.push('$basePath/kul'));
  await tester.pumpAndSettle();
  // Yazışmadaki sonsuz animasyonlar açılmadan önce panel yerleşmiş olur.
  Motion.debugDisableLoops = !loops;
  await tester.tap(find.byTooltip('Sesli konuş'));
  if (!loops) await tester.pumpAndSettle();
  return router;
}

/// Selam okunup dinlemeye geçilir.
Future<void> _finishSpeaking(WidgetTester tester, FakeKulVoice voice) async {
  voice.completeSpeaking();
  await tester.pumpAndSettle();
}

/// Kullanıcı [words] der ve susar.
Future<void> _say(WidgetTester tester, FakeKulVoice voice, String words) async {
  if (words.isNotEmpty) voice.onResult!(words, true);
  voice.onDone!();
  await tester.pumpAndSettle();
}

Finder _inVoiceMode(Finder finder) =>
    find.descendant(of: find.byType(KulVoiceModeScreen), matching: finder);

KulMascot _mascot(WidgetTester tester) =>
    tester.widget<KulMascot>(_inVoiceMode(find.byType(KulMascot)));

void main() {
  testWidgets('açılışta selam okunur, bitince dinler', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice);

    expect(voice.spoken, ['Merhaba! Seni dinliyorum.']);
    expect(find.text('Merhaba!'), findsOneWidget);
    expect(_mascot(tester).mood, KulMood.happy);
    expect(_mascot(tester).waving, isTrue);
    expect(_mascot(tester).size, 220);
    expect(voice.listenCount, 0);

    await _finishSpeaking(tester, voice);
    expect(find.text('Seni dinliyorum…'), findsOneWidget);
    expect(voice.listenCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('soru sorulur, cevap okunur ve yeniden dinlenir', (tester) async {
    final voice = FakeKulVoice();
    final pending = Completer<void>();
    final ai = FakeKulAi(pending: pending);
    await _pump(tester, voice, ai: ai);
    await _finishSpeaking(tester, voice);

    voice.onResult!('yarın hava', false);
    await tester.pump();
    expect(_inVoiceMode(find.text('yarın hava')), findsOneWidget);

    await _say(tester, voice, 'yarın hava nasıl olacak');
    expect(find.text('Düşünüyorum…'), findsOneWidget);
    expect(_mascot(tester).mood, KulMood.scan);
    expect(ai.voices, [true]);

    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Konuşuyorum…'), findsOneWidget);
    expect(_mascot(tester).speaking, isTrue);
    expect(voice.spoken.last, 'Yapay zekâ metni');
    expect(_inVoiceMode(find.text('Yapay zekâ metni')), findsOneWidget);

    await _finishSpeaking(tester, voice);
    expect(find.text('Seni dinliyorum…'), findsOneWidget);
    expect(voice.listenCount, 2);

    await tester.tap(find.byTooltip('Yazışmaya dön'));
    await tester.pumpAndSettle();
    expect(find.byType(KulVoiceModeScreen), findsNothing);
    expect(find.text('yarın hava nasıl olacak'), findsOneWidget);
    expect(find.text('Yapay zekâ metni'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('iki boş dinlemede duraklatılır', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice);
    await _finishSpeaking(tester, voice);

    await _say(tester, voice, '');
    expect(find.text('Seni dinliyorum…'), findsOneWidget);
    expect(voice.listenCount, 2);

    await _say(tester, voice, '');
    expect(find.text('Konuşmak için mikrofona dokun'), findsOneWidget);
    expect(voice.listenCount, 2);
  });

  testWidgets('mikrofon düğmesi duraklatır ve sürdürür', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice);
    await _finishSpeaking(tester, voice);

    await tester.tap(find.byTooltip('Dinlemeyi durdur'));
    await tester.pumpAndSettle();
    expect(find.text('Konuşmak için mikrofona dokun'), findsOneWidget);
    expect(find.byIcon(Icons.mic_off), findsOneWidget);

    await tester.tap(find.byTooltip('Dinlemeye başla'));
    await tester.pumpAndSettle();
    expect(find.text('Seni dinliyorum…'), findsOneWidget);
    expect(voice.listenCount, 2);
  });

  testWidgets('konuşurken dokununca okuma kesilir', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice);
    await _finishSpeaking(tester, voice);
    await _say(tester, voice, 'selam');
    expect(find.text('Konuşuyorum…'), findsOneWidget);
    final stops = voice.stopCount;

    await tester.tap(find.byTooltip('Dinlemeye başla'));
    await tester.pumpAndSettle();

    expect(voice.stopCount, greaterThan(stops));
    expect(voice.speakingNotifier.value, isFalse);
    expect(find.text('Seni dinliyorum…'), findsOneWidget);
    expect(voice.listenCount, 2);
  });

  for (final (status, button) in [
    (KulMicStatus.denied, 'İzin ver'),
    (KulMicStatus.permanentlyDenied, 'Ayarlara git'),
  ]) {
    testWidgets('izin yokken $button düğmesi çıkar', (tester) async {
      final voice = FakeKulVoice()..micStatus = status;
      await _pump(tester, voice);

      expect(
        find.text('Sesli konuşmak için mikrofon izni gerekiyor'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, button), findsOneWidget);
      expect(_mascot(tester).mood, KulMood.alert);
      expect(voice.spoken, isEmpty);
    });
  }

  testWidgets('ses tanıma yoksa uyarı gösterilir', (tester) async {
    final voice = FakeKulVoice()..micStatus = KulMicStatus.unavailable;
    await _pump(tester, voice);

    expect(
      find.text('Bu telefonda ses tanıma yok, yazışmadan devam edebilirsin'),
      findsOneWidget,
    );
    expect(_mascot(tester).mood, KulMood.sleepy);
  });

  testWidgets('Türkçe ses yoksa cevap altyazıda, uyarı bir kez', (
    tester,
  ) async {
    const warning =
        'Telefonunda Türkçe ses paketi yok, cevaplarımı yazıyla göstereceğim.';
    final voice = FakeKulVoice(hasTurkishVoice: false);
    await _pump(tester, voice);

    expect(find.text(warning), findsWidgets);
    expect(find.text('Seni dinliyorum…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(warning), findsNothing);

    await _say(tester, voice, 'selam');
    expect(
      _inVoiceMode(find.textContaining('Seni gördüğüme sevindim.')),
      findsOneWidget,
    );
    expect(find.text('Seni dinliyorum…'), findsOneWidget);
    expect(find.text(warning), findsNothing);
  });

  for (final tooltip in ['Sesli modu kapat', 'Yazışmaya dön']) {
    testWidgets('$tooltip ekranı kapatır, dinleme durur', (tester) async {
      final voice = FakeKulVoice();
      await _pump(tester, voice);
      await _finishSpeaking(tester, voice);
      final stops = voice.stopCount;

      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();

      expect(find.byType(KulVoiceModeScreen), findsNothing);
      expect(find.byTooltip('Sesli konuş'), findsOneWidget);
      expect(voice.stopCount, greaterThan(stops));
      expect(voice.listenCount, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('geri tuşu dinlemeyi durdurur', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice);
    await _finishSpeaking(tester, voice);
    final stops = voice.stopCount;

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(KulVoiceModeScreen), findsNothing);
    expect(voice.stopCount, greaterThan(stops));
    expect(voice.listenCount, 1);
  });

  testWidgets('arka plana geçince duraklar, dönünce dinlemez', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice);
    await _finishSpeaking(tester, voice);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(find.text('Konuşmak için mikrofona dokun'), findsOneWidget);
    expect(voice.listenCount, 1);
  });

  testWidgets('eylemli cevapta düğme ekranı yazışmanın üstüne açar', (
    tester,
  ) async {
    final voice = FakeKulVoice();
    final router = await _pump(tester, voice);
    await _finishSpeaking(tester, voice);
    await _say(tester, voice, 'ailemi nasıl eklerim');

    await tester.tap(find.text('Ailemi aç'));
    await tester.pumpAndSettle();

    expect(find.text('sayfa: ailem'), findsOneWidget);
    expect(find.byType(KulVoiceModeScreen), findsNothing);
    expect(router.state.uri.path, '/home/family');

    // Geri tuşu sesli moda değil yazışmaya döner.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(KulChatPanel), findsOneWidget);
    expect(find.byType(KulVoiceModeScreen), findsNothing);
    expect(router.state.uri.path, '/home/kul');
  });

  testWidgets('aile üyesine analiz düğmesi çıkmaz', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice, basePath: '/family');
    await _finishSpeaking(tester, voice);
    await _say(tester, voice, 'mesaj analiz etmek istiyorum');

    expect(_inVoiceMode(find.text('Cevap 4 metni')), findsOneWidget);
    expect(find.text('Mesajı analiz et'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ses düzeyi halkaları büyütür', (tester) async {
    addTearDown(() => Motion.debugDisableLoops = true);
    final voice = FakeKulVoice();
    await _pump(tester, voice, loops: true);
    // Sonsuz animasyonlar yüzünden `pumpAndSettle` kullanılamaz.
    Future<void> wait() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await wait();
    voice.completeSpeaking();
    await wait();
    double ringSize(int index) =>
        tester.getSize(find.byKey(ValueKey('kul-ring-$index'))).width;

    voice.emitSoundLevel(-2);
    await wait();
    expect(ringSize(0), closeTo(220 * 1.15, 0.5));
    expect(ringSize(2), closeTo(220 * 1.55, 0.5));

    voice.emitSoundLevel(10);
    await wait();
    expect(ringSize(0), closeTo(220 * 1.40, 0.5));
    expect(ringSize(2), closeTo(220 * 2.0, 0.5));
  });

  testWidgets('hareketler kapalıyken animasyon çalışmaz', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice);
    await _finishSpeaking(tester, voice);
    voice.emitSoundLevel(10);
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey('kul-ring-0'))).width,
      closeTo(220 * 1.275, 0.5),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });
}
