import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/family_person.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/models/user_profile.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/family_provider.dart';
import 'package:kulyutmaz/providers/feed_provider.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/providers/notification_provider.dart';
import 'package:kulyutmaz/screens/game/game_home_card.dart';
import 'package:kulyutmaz/screens/home/family_home_screen.dart';
import 'package:kulyutmaz/widgets/home_nav_tile.dart';
import 'package:kulyutmaz/widgets/role_home_scaffold.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_kul_voice.dart';
import 'helpers/test_kul_answers.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('3 kutu, sonuncusu tam genişlikte; en sonda oyun kartı', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          unreadFamilyAlertCountProvider.overrideWith((ref) async => 0),
          recentVerifiedCountProvider.overrideWith((ref) async => 0),
          familyMembersProvider.overrideWith((ref) async => <FamilyPerson>[]),
          unreadNotificationCountProvider.overrideWith((ref) async => 0),
          kulAnswersProvider.overrideWith((ref) async => buildTestKulAnswers()),
          kulVoiceProvider.overrideWithValue(FakeKulVoice()),
          currentProfileProvider.overrideWith(
            (ref) async => const UserProfile(id: '1', fullName: 'Elif Kaya'),
          ),
          roleStateProvider.overrideWith(
            (ref) async =>
                const RoleState(role: AppRole.familyViewer, isActive: true),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const FamilyHomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tiles = find.byType(HomeNavTile);
    expect(tiles, findsNWidgets(3));
    final grid = tester.getRect(find.byType(HomeNavGrid));
    expect(tester.getSize(tiles.at(2)).width, grid.width);
    expect(find.text(AppStrings.familyLinksCardTitle), findsOneWidget);
    // Ayrı bir "Tespit nasıl çalışır?" kartı yoktur.
    expect(find.text(AppStrings.howItWorksTitle), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(GameHomeCard)).dy,
      greaterThan(grid.bottom),
    );
    final scaffold = tester.widget<RoleHomeScaffold>(
      find.byType(RoleHomeScaffold),
    );
    expect(scaffold.children.last, isA<GameHomeCard>());
    expect(tester.takeException(), isNull);
  });
}
