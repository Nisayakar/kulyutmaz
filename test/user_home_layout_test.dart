import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/family_person.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/models/user_profile.dart';
import 'package:kulyutmaz/providers/analysis_provider.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/family_provider.dart';
import 'package:kulyutmaz/providers/feed_provider.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/providers/notification_provider.dart';
import 'package:kulyutmaz/providers/sms_protection_provider.dart';
import 'package:kulyutmaz/screens/game/game_home_card.dart';
import 'package:kulyutmaz/screens/home/user_home_screen.dart';
import 'package:kulyutmaz/widgets/home_nav_tile.dart';
import 'package:kulyutmaz/widgets/kul_bubble.dart';
import 'package:kulyutmaz/widgets/role_home_scaffold.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_kul_voice.dart';
import 'helpers/test_kul_answers.dart';

class _Protection extends SmsProtectionNotifier {
  @override
  Future<bool> build() async => true;
}

Future<void> _pump(WidgetTester tester, {Widget? home}) async {
  SharedPreferences.setMockInitialValues({});
  // Bütün kartlar kaydırmadan dokunulabilsin.
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (_, _) => home ?? const UserHomeScreen()),
      for (final path in [
        '/home/analyze',
        '/home/reports',
        '/home/feed',
        '/home/family',
        '/how-it-works',
      ])
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text('sayfa: $path')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        analysisHistoryProvider.overrideWith((ref) async => <AnalysisRecord>[]),
        recentVerifiedCountProvider.overrideWith((ref) async => 2),
        familyMembersProvider.overrideWith((ref) async => <FamilyPerson>[]),
        unreadNotificationCountProvider.overrideWith((ref) async => 0),
        smsProtectionProvider.overrideWith(_Protection.new),
        kulAnswersProvider.overrideWith((ref) async => buildTestKulAnswers()),
        kulVoiceProvider.overrideWithValue(FakeKulVoice()),
        currentProfileProvider.overrideWith(
          (ref) async => const UserProfile(id: '1', fullName: 'Elif Kaya'),
        ),
        roleStateProvider.overrideWith(
          (ref) async => const RoleState(role: AppRole.user, isActive: true),
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

const _titles = [
  AppStrings.myReportsTitle,
  AppStrings.feedTitle,
  AppStrings.familyTitle,
  AppStrings.howItWorksTitle,
];

Finder _tile(String title) =>
    find.descendant(of: find.byType(HomeNavTile), matching: find.text(title));

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('ızgarada 4 kutu, oyun kartı en sonda', (tester) async {
    await _pump(tester);

    expect(
      find.descendant(
        of: find.byType(HomeNavGrid),
        matching: find.byType(HomeNavTile),
      ),
      findsNWidgets(4),
    );
    for (final title in _titles) {
      expect(_tile(title), findsOneWidget);
    }
    // Ayrı bir "Tespit nasıl çalışır?" kartı yoktur.
    expect(find.text(AppStrings.howItWorksTitle), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(GameHomeCard)).dy,
      greaterThan(tester.getBottomLeft(find.byType(HomeNavGrid)).dy),
    );
    final scaffold = tester.widget<RoleHomeScaffold>(
      find.byType(RoleHomeScaffold),
    );
    expect(scaffold.children.last, isA<GameHomeCard>());
  });

  testWidgets('geçmiş boşken ipucu kartı analize götürür', (tester) async {
    await _pump(tester);
    expect(find.byType(KulBubble), findsNothing);

    await tester.tap(find.text(AppStrings.recentChecksEmpty));
    await tester.pumpAndSettle();

    expect(find.text('sayfa: /home/analyze'), findsOneWidget);
  });

  for (final (title, path) in [
    (AppStrings.myReportsTitle, '/home/reports'),
    (AppStrings.feedTitle, '/home/feed'),
    (AppStrings.familyTitle, '/home/family'),
    (AppStrings.howItWorksTitle, '/how-it-works'),
  ]) {
    testWidgets('"$title" kutusu $path açar', (tester) async {
      await _pump(tester);

      await tester.tap(_tile(title));
      await tester.pumpAndSettle();

      expect(find.text('sayfa: $path'), findsOneWidget);
    });
  }

  testWidgets('varsayılan iskelette "Tespit nasıl çalışır?" kartı kalır', (
    tester,
  ) async {
    await _pump(
      tester,
      home: const RoleHomeScaffold(title: AppStrings.adminPanelTitle),
    );

    expect(find.text(AppStrings.howItWorksTitle), findsOneWidget);
  });
}
