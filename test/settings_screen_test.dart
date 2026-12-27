import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/settings_provider.dart';
import 'package:kulyutmaz/screens/account/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester, AppRole role) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        roleStateProvider.overrideWith(
          (ref) async => RoleState(role: role, isActive: true),
        ),
        batteryOptimizationIgnoredProvider.overrideWith((ref) async => false),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const SettingsScreen(basePath: '/home'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final role in [AppRole.user, AppRole.familyViewer]) {
    testWidgets('${role.name}: Kül bölümü vardır ve kaydedilir', (
      tester,
    ) async {
      await _pump(tester, role);

      expect(find.text('KÜL'), findsOneWidget);
      final tile = find.widgetWithText(SwitchListTile, 'Akıllı cevaplar');
      expect(tester.widget<SwitchListTile>(tile).value, isTrue);

      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(tester.widget<SwitchListTile>(tile).value, isFalse);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getBool('kul_ai_enabled'), isFalse);
    });
  }

  for (final role in [AppRole.admin, AppRole.analyst]) {
    testWidgets('${role.name}: Kül bölümü yoktur', (tester) async {
      await _pump(tester, role);

      expect(find.text('KÜL'), findsNothing);
      expect(find.text('Akıllı cevaplar'), findsNothing);
    });
  }
}
