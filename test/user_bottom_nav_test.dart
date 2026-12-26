import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/providers/analysis_provider.dart';
import 'package:kulyutmaz/widgets/user_bottom_nav.dart';

GoRouter _router(String initialLocation) {
  Widget page(String name, UserTab tab) => Scaffold(
    body: Text('sayfa: $name'),
    bottomNavigationBar: UserBottomNav(current: tab),
  );

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/home', builder: (_, _) => page('ana', UserTab.home)),
      GoRoute(
        path: '/home/history',
        builder: (_, _) => page('geçmiş', UserTab.history),
      ),
      GoRoute(
        path: '/home/analyze',
        builder: (_, _) => const Scaffold(body: Text('sayfa: analiz')),
      ),
    ],
  );
}

Future<ProviderContainer> _pump(WidgetTester tester, String location) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final router = _router(location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('beş dokunma hedefi ve seçili öğe', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, '/home/history');

    expect(
      find.descendant(
        of: find.byType(UserBottomNav),
        matching: find.byWidgetPredicate((widget) => widget is InkResponse),
      ),
      findsNWidgets(5),
    );
    expect(
      tester.getSemantics(find.text('Geçmiş')),
      isSemantics(label: 'Geçmiş', isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Akış')),
      isSemantics(label: 'Akış', isSelected: false),
    );
    expect(find.byTooltip('Mesaj analiz et'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('taşan orta düğmenin üstü de dokunulabilir', (tester) async {
    await _pump(tester, '/home');

    final top = tester.getTopLeft(find.byTooltip('Mesaj analiz et'));
    await tester.tapAt(top + const Offset(26, 6));
    await tester.pumpAndSettle();

    expect(find.text('sayfa: analiz'), findsOneWidget);
  });

  testWidgets('sekmeden geri tuşu ana sayfaya döner', (tester) async {
    await _pump(tester, '/home');
    await tester.tap(find.text('Geçmiş'));
    await tester.pumpAndSettle();
    expect(find.text('sayfa: geçmiş'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();

    expect(find.text('sayfa: ana'), findsOneWidget);
  });

  testWidgets('sekmedeyken paylaşılan metin gelirse ana sayfaya geçilir', (
    tester,
  ) async {
    final container = await _pump(tester, '/home/history');

    container.read(pendingSharedTextProvider.notifier).set('paylaşılan');
    await tester.pumpAndSettle();

    expect(find.text('sayfa: ana'), findsOneWidget);
  });
}
