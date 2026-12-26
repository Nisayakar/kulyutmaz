import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/providers/family_provider.dart';
import 'package:kulyutmaz/screens/family/family_alerts_home_card.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';

const _calmText =
    'Şu an yeni uyarı yok. Bir şey olursa sana hemen haber veririm.';

Future<void> _pump(WidgetTester tester, int unread) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: FamilyAlertsHomeCard()),
      ),
      GoRoute(
        path: '/family/alerts',
        builder: (_, _) => const Scaffold(body: Text('sayfa: uyarılar')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        unreadFamilyAlertCountProvider.overrideWith((ref) async => unread),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

KulMood _mood(WidgetTester tester) =>
    tester.widget<KulMascot>(find.byType(KulMascot)).mood;

void main() {
  testWidgets('okunmamış uyarı varken alarm kartı', (tester) async {
    await _pump(tester, 2);

    expect(find.text('2 okunmamış uyarı'), findsOneWidget);
    expect(find.text(_calmText), findsNothing);
    expect(_mood(tester), KulMood.alarm);

    await tester.tap(find.text('Uyarıları gör'));
    await tester.pumpAndSettle();

    expect(find.text('sayfa: uyarılar'), findsOneWidget);
  });

  testWidgets('uyarı yokken sakin kart', (tester) async {
    await _pump(tester, 0);

    expect(find.text('Uyarıları gör'), findsNothing);
    expect(_mood(tester), KulMood.happy);

    await tester.tapAt(tester.getCenter(find.text(_calmText)));
    await tester.pumpAndSettle();

    expect(find.text('sayfa: uyarılar'), findsOneWidget);
  });
}
