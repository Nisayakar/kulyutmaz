import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/kul_chat.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/kul_chat_controller.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/screens/kul/kul_chat_panel.dart';
import 'package:kulyutmaz/screens/kul/kul_sheet_page.dart';
import 'package:kulyutmaz/services/kul_ai_service.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_kul_ai.dart';
import 'helpers/fake_kul_voice.dart';
import 'helpers/test_kul_answers.dart';

Future<void> _pump(
  WidgetTester tester, {
  FakeKulVoice? voice,
  String basePath = '/home',
  KulChatController Function()? controller,
  FakeKulAi? ai,
  bool aiEnabled = true,
}) async {
  SharedPreferences.setMockInitialValues({'kul_ai_enabled': aiEnabled});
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
        builder: (_, _) => const Scaffold(body: Text('sayfa: sesli')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        kulAnswersProvider.overrideWith((ref) async => buildTestKulAnswers()),
        kulVoiceProvider.overrideWithValue(voice ?? FakeKulVoice()),
        kulAiProvider.overrideWithValue(ai ?? FakeKulAi()),
        if (controller != null) kulChatProvider.overrideWith(controller),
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
}

/// Art arda iki Kül mesajı içeren yazışma.
class _TwoMessages extends KulChatController {
  @override
  KulChatState build() {
    super.build();
    return const KulChatState(
      messages: [
        KulChatMessage(id: 0, fromUser: false, text: 'ilk mesaj'),
        KulChatMessage(id: 1, fromUser: false, text: 'ikinci mesaj'),
      ],
    );
  }
}

final _bigMascot = find.byWidgetPredicate(
  (widget) => widget is KulMascot && widget.size == 96,
);
final _smallMascot = find.byWidgetPredicate(
  (widget) => widget is KulMascot && widget.size == 40,
);

IconButton _sendButton(WidgetTester tester) => tester.widget<IconButton>(
  find.ancestor(
    of: find.byIcon(Icons.arrow_upward),
    matching: find.byType(IconButton),
  ),
);

Future<void> _finishReply(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('karşılama ve öneri çipleri görünür', (tester) async {
    await _pump(tester);

    expect(find.textContaining('! Ben Kül.'), findsOneWidget);
    expect(find.byType(ActionChip), findsWidgets);
    expect(find.text('çevrimiçi'), findsOneWidget);
  });

  testWidgets('çipe dokununca cevap ve eylem düğmesi çıkar', (tester) async {
    await _pump(tester);

    final chip = find.widgetWithText(
      ActionChip,
      'Bir mesajı nasıl kontrol ederim?',
    );
    // Çip satırı yatay ve tembeldir.
    await tester.dragUntilVisible(
      chip,
      find.byType(ActionChip).first,
      const Offset(-200, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await _finishReply(tester);

    expect(find.text('Cevap 4 metni'), findsOneWidget);
    expect(find.text('Mesajı analiz et'), findsOneWidget);
  });

  testWidgets('yazılan soru gönderilir', (tester) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(find.byTooltip('Gönder'), findsNothing);

    await tester.enterText(find.byType(TextField), 'selam');
    await tester.pumpAndSettle();
    expect(_sendButton(tester).onPressed, isNotNull);

    await tester.tap(find.byIcon(Icons.arrow_upward));
    await _finishReply(tester);
    expect(find.textContaining('Seni gördüğüme sevindim.'), findsOneWidget);
  });

  testWidgets('üstte yalnızca kapatma düğmesi vardır', (tester) async {
    await _pump(tester);

    expect(find.byTooltip('Kapat'), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsNothing);
    expect(find.byIcon(Icons.volume_up_outlined), findsNothing);
    expect(find.byIcon(Icons.mic_none), findsNothing);
  });

  testWidgets('boş alanda Sesli konuş, metinle Gönder görünür', (tester) async {
    await _pump(tester);
    expect(find.byTooltip('Sesli konuş'), findsOneWidget);
    expect(find.byTooltip('Gönder'), findsNothing);

    await tester.enterText(find.byType(TextField), 'selam');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Gönder'), findsOneWidget);
    expect(find.byTooltip('Sesli konuş'), findsNothing);
  });

  testWidgets('Sesli konuş sesli modu açar', (tester) async {
    await _pump(tester);

    await tester.tap(find.byTooltip('Sesli konuş'));
    await tester.pumpAndSettle();

    expect(find.text('sayfa: sesli'), findsOneWidget);
  });

  testWidgets('yazışmada Kül sesli konuşmaz', (tester) async {
    final voice = FakeKulVoice();
    await _pump(tester, voice: voice);

    await tester.enterText(find.byType(TextField), 'selam');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await _finishReply(tester);

    expect(voice.spoken, isEmpty);
  });

  testWidgets('aile ekranı 360 dp genişlikte taşmaz', (tester) async {
    await _pump(tester, basePath: '/family');

    await tester.enterText(find.byType(TextField), 'yarın hava nasıl olacak');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await _finishReply(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('panelin üstünde büyük Kül oturur', (tester) async {
    await _pump(tester);

    expect(_bigMascot, findsOneWidget);
    final panelTop = tester.getTopLeft(find.byType(KulChatPanel)).dy;
    expect(tester.getTopLeft(_bigMascot).dy, panelTop - 48);
    expect(tester.getSize(find.byType(KulChatPanel)).height, 740 * 0.92);
  });

  testWidgets('aşağı oku paneli kapatır', (tester) async {
    await _pump(tester);

    await tester.tap(find.byTooltip('Kapat'));
    await tester.pumpAndSettle();

    expect(find.byType(KulChatPanel), findsNothing);
    expect(find.text('sayfa: ana'), findsOneWidget);
  });

  testWidgets('art arda mesajlarda yalnızca sonuncusunda küçük Kül vardır', (
    tester,
  ) async {
    await _pump(tester, controller: _TwoMessages.new);

    expect(find.text('ilk mesaj'), findsOneWidget);
    expect(find.text('ikinci mesaj'), findsOneWidget);
    expect(_smallMascot, findsOneWidget);
    expect(
      tester.getTopLeft(find.text('ilk mesaj')).dx,
      tester.getTopLeft(find.text('ikinci mesaj')).dx,
    );
  });

  testWidgets('mesajlar gizlilik notunun hemen altından başlar', (
    tester,
  ) async {
    await _pump(tester);

    final note = find.textContaining('Kül bilmediği soruları');
    final welcome = find.textContaining('! Ben Kül.');
    final list = find.ancestor(of: welcome, matching: find.byType(ListView));
    expect(
      tester.getTopLeft(note).dy - tester.getTopLeft(list).dy,
      lessThan(32),
    );
    expect(
      tester.getTopLeft(welcome).dy - tester.getBottomLeft(note).dy,
      lessThan(60),
    );
  });

  testWidgets('düşünürken durum satırı değişir, cevapta etiket çıkmaz', (
    tester,
  ) async {
    final pending = Completer<void>();
    final ai = FakeKulAi(
      pending: pending,
      reply: const KulAiReply(
        answer: 'Şifreni değiştir.',
        action: null,
        remaining: 3,
      ),
    );
    await _pump(tester, ai: ai);

    await tester.enterText(
      find.byType(TextField),
      'numaram 0532 123 45 67 IBAN TR12 0006 4000 0011 2345 6789 01',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('düşünüyor…'), findsOneWidget);

    pending.complete();
    await _finishReply(tester);
    expect(find.text('Şifreni değiştir.'), findsOneWidget);
    expect(find.textContaining('Yapay zekâ cevabı'), findsNothing);
    expect(find.textContaining('gizlendi'), findsNothing);
    expect(find.textContaining('hakkın kaldı'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('akıllı cevaplar kapalıyken gizlilik notu değişir', (
    tester,
  ) async {
    await _pump(tester, aiEnabled: false);

    expect(
      find.textContaining('Yazdıkların telefonundan çıkmaz.'),
      findsOneWidget,
    );
  });

  testWidgets('uzun yazışmada son mesaja kaydırılır', (tester) async {
    await _pump(tester);

    for (var i = 0; i < 6; i++) {
      await tester.enterText(find.byType(TextField), 'ailemi nasıl eklerim');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await _finishReply(tester);
    }

    final list = tester.widget<ListView>(
      find.ancestor(
        of: find.text('Cevap 3 metni').last,
        matching: find.byType(ListView),
      ),
    );
    expect(list.controller!.position.extentAfter, 0);
    expect(list.controller!.offset, greaterThan(0));
  });
}
