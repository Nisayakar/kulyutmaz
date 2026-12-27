import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/models/user_profile.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/family_provider.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/providers/sms_protection_provider.dart';
import 'package:kulyutmaz/screens/home/family_home_screen.dart';
import 'package:kulyutmaz/screens/kul/kul_buddy.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_kul_voice.dart';
import 'helpers/test_kul_answers.dart';

class _Protection extends SmsProtectionNotifier {
  _Protection(this.enabled);

  final bool enabled;

  @override
  Future<bool> build() async => enabled;
}

final _buddy = find.byType(KulBuddy);
final _mascot = find.descendant(of: _buddy, matching: find.byType(KulMascot));
final _greeting = find.textContaining('Bir şey sormak ister misin?');

KulMood _mood(WidgetTester tester) => tester.widget<KulMascot>(_mascot).mood;

/// [home] verilmezse yalnızca Kül'ün durduğu boş bir sayfa açılır.
Future<void> _pump(
  WidgetTester tester, {
  String basePath = '/home',
  bool protected = true,
  Widget? home,
  Map<String, Object> preferences = const {},
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: basePath,
    routes: [
      GoRoute(
        path: basePath,
        builder: (_, _) => home ?? Scaffold(body: KulBuddy(basePath: basePath)),
      ),
      GoRoute(
        path: '$basePath/kul',
        builder: (_, _) => const Scaffold(body: Text('sayfa: sohbet')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        kulAnswersProvider.overrideWith((ref) async => buildTestKulAnswers()),
        kulVoiceProvider.overrideWithValue(FakeKulVoice()),
        smsProtectionProvider.overrideWith(() => _Protection(protected)),
        unreadFamilyAlertCountProvider.overrideWith((ref) async => 0),
        currentProfileProvider.overrideWith(
          (ref) async => const UserProfile(id: '1', fullName: 'Elif Kaya'),
        ),
        roleStateProvider.overrideWith(
          (ref) async =>
              const RoleState(role: AppRole.familyViewer, isActive: true),
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));
  setUp(KulBuddy.debugResetGreeting);

  testWidgets('Kül aile ana sayfasında durur, eski kart yoktur', (
    tester,
  ) async {
    await _pump(tester, basePath: '/family', home: const FamilyHomeScreen());

    expect(_buddy, findsOneWidget);
    expect(find.text('Aklına takılanı yaz ya da sesli sor'), findsNothing);
    expect(find.bySemanticsLabel("Kül'e sor"), findsOneWidget);
  });

  testWidgets('selam balonu 6 saniye sonra kaybolur ve bir kez çıkar', (
    tester,
  ) async {
    await _pump(tester);
    expect(_greeting, findsNothing);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(_greeting, findsOneWidget);
    expect(find.textContaining('Elif!'), findsOneWidget);
    expect(_mood(tester), KulMood.happy);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(_greeting, findsNothing);
    expect(_mood(tester), KulMood.calm);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_greeting, findsNothing);
  });

  testWidgets('dokununca sohbet açılır', (tester) async {
    await _pump(tester);

    await tester.tap(_mascot);
    await tester.pumpAndSettle();

    expect(find.text('sayfa: sohbet'), findsOneWidget);
  });

  testWidgets('balona dokununca da sohbet açılır', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    await tester.tap(_greeting);
    await tester.pumpAndSettle();

    expect(find.text('sayfa: sohbet'), findsOneWidget);
  });

  testWidgets('ilk konum sağ altta, alt menünün üstündedir', (tester) async {
    await _pump(tester);

    expect(tester.getTopRight(_mascot).dx, 360 - 12);
    expect(tester.getBottomLeft(_mascot).dy, 740 - 86);
  });

  testWidgets('sürükleyip bırakınca en yakın kenara yapışır ve saklanır', (
    tester,
  ) async {
    await _pump(tester);

    await tester.drag(_mascot, const Offset(-230, -200));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(_mascot).dx, 12);
    final preferences = await SharedPreferences.getInstance();
    final saved =
        jsonDecode(preferences.getString('kul_buddy_position')!)
            as Map<String, dynamic>;
    expect(saved['side'], 'left');
    expect(saved['ratio'], inExclusiveRange(0, 1));
  });

  testWidgets('yukarıda güvenli alanın 80 piksel altında durur', (
    tester,
  ) async {
    await _pump(tester);

    await tester.drag(_mascot, const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(_mascot).dy, 80);
  });

  testWidgets('kayıtlı konumla açılınca o kenarda durur', (tester) async {
    await _pump(
      tester,
      preferences: {'kul_buddy_position': '{"side":"left","ratio":0}'},
    );

    expect(tester.getTopLeft(_mascot), const Offset(12, 80));
  });

  testWidgets('bozuk kayıtta ilk konum', (tester) async {
    await _pump(tester, preferences: {'kul_buddy_position': '{bozuk'});

    expect(tester.getTopRight(_mascot).dx, 360 - 12);
  });

  testWidgets('koruma kapalıyken uyur', (tester) async {
    await _pump(tester, protected: false);

    expect(_mood(tester), KulMood.sleepy);
  });
}
