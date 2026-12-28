import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/core/theme/game_colors.dart';
import 'package:kulyutmaz/models/admin_brand.dart';
import 'package:kulyutmaz/models/rule_set.dart';
import 'package:kulyutmaz/providers/admin_provider.dart';
import 'package:kulyutmaz/providers/game_provider.dart';
import 'package:kulyutmaz/providers/rule_set_provider.dart';
import 'package:kulyutmaz/screens/admin/admin_game_fake_edit_screen.dart';

import 'helpers/fake_game_repository.dart';
import 'helpers/test_rule_set.dart';

class _RuleSet extends RuleSetNotifier {
  @override
  Future<RuleSet> build() async => buildTestRuleSet();
}

Future<FakeGameRepository> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = FakeGameRepository();
  final router = GoRouter(
    initialLocation: '/admin/oyun',
    routes: [
      GoRoute(
        path: '/admin/oyun',
        builder: (context, state) => const Scaffold(body: Text('liste')),
      ),
      GoRoute(
        path: '/admin/oyun/:id',
        builder: (context, state) =>
            AdminGameFakeEditScreen(id: state.pathParameters['id']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gameRepositoryProvider.overrideWithValue(repository),
        ruleSetProvider.overrideWith(_RuleSet.new),
        adminBrandsProvider.overrideWith((ref) async => <AdminBrand>[]),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  router.push('/admin/oyun/new');
  await tester.pumpAndSettle();
  return repository;
}

Future<void> _enter(WidgetTester tester, String label, String text) =>
    tester.enterText(find.widgetWithText(TextFormField, label), text);

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.adminSave));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('boş form kaydetmez', (tester) async {
    final repository = await _pump(tester);
    await _save(tester);

    expect(repository.saved, isEmpty);
    expect(find.text(AppStrings.gameDomainInvalid), findsOneWidget);
    expect(find.text(AppStrings.gameTrickInvalid), findsOneWidget);
    expect(find.text(AppStrings.gameReasonInvalid), findsOneWidget);
  });

  testWidgets('hileli kısım adreste yoksa ve adres resmiyse hata', (
    tester,
  ) async {
    final repository = await _pump(tester);
    await _enter(tester, AppStrings.gameDomainLabel, 'ptt.gov.tr');
    await _enter(tester, AppStrings.gameTrickLabel, 'banka');
    await _save(tester);

    expect(repository.saved, isEmpty);
    expect(find.text(AppStrings.gameDomainOfficial), findsOneWidget);
    expect(find.text(AppStrings.gameTrickInvalid), findsOneWidget);
  });

  testWidgets('önizlemede hileli kısım vurgulanır', (tester) async {
    await _pump(tester);
    await _enter(tester, AppStrings.gameDomainLabel, 'ptt-kargo.com');
    await _enter(tester, AppStrings.gameTrickLabel, '-kargo');
    await tester.pumpAndSettle();

    final highlighted = tester.widget<Text>(find.text('-kargo').last);
    expect(highlighted.style!.color, GameColors.trickText);
  });

  testWidgets('kaydedince geri döner', (tester) async {
    final repository = await _pump(tester);
    await _enter(tester, AppStrings.gameDomainLabel, 'PTT-Kargo.com');
    await _enter(tester, AppStrings.gameTrickLabel, '-kargo');
    await _enter(
      tester,
      AppStrings.gameReasonLabel,
      "PTT'nin adresi ptt.gov.tr ile biter.",
    );
    await _save(tester);

    expect(repository.saved.single.toJson()['domain'], 'ptt-kargo.com');
    expect(find.text('liste'), findsOneWidget);
    expect(find.text(AppStrings.gameAdminSaved), findsOneWidget);
  });
}
