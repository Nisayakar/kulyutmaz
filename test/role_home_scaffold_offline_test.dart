import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/models/user_profile.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/notification_provider.dart';
import 'package:kulyutmaz/widgets/error_view.dart';
import 'package:kulyutmaz/widgets/loading_view.dart';
import 'package:kulyutmaz/widgets/role_home_scaffold.dart';

const _offline = AppException(AppStrings.noInternet);

Future<void> _pump(
  WidgetTester tester,
  Future<UserProfile?> Function() profile,
) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentProfileProvider.overrideWith((ref) => profile()),
        roleStateProvider.overrideWith(
          (ref) async => const RoleState(role: AppRole.user, isActive: true),
        ),
        unreadNotificationCountProvider.overrideWith((ref) async => 0),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const RoleHomeScaffold(
          title: AppStrings.appName,
          children: [Text('kart')],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('internet hatasında ana sayfa adsız çizilir', (tester) async {
    await _pump(tester, () async => throw _offline);

    expect(find.text('kart'), findsOneWidget);
    expect(find.text(AppStrings.homeGreetingNoName), findsOneWidget);
    expect(find.text(AppStrings.offlineHomeNotice), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byType(ErrorView), findsNothing);
  });

  testWidgets('internet dışı hatada hata görünümü çıkar', (tester) async {
    await _pump(
      tester,
      () async => throw const AppException(AppStrings.genericError),
    );

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('kart'), findsNothing);
  });

  testWidgets('Tekrar dene profili yeniden okur, sayfa kaybolmaz', (
    tester,
  ) async {
    final second = Completer<UserProfile?>();
    var reads = 0;
    await _pump(tester, () async {
      if (++reads == 1) throw _offline;
      return second.future;
    });

    await tester.tap(find.text(AppStrings.retry));
    await tester.pump();

    expect(reads, 2);
    expect(find.text('kart'), findsOneWidget);
    expect(find.byType(LoadingView), findsNothing);

    second.complete(const UserProfile(id: 'u1', fullName: 'Elif Kaya'));
    await tester.pumpAndSettle();

    expect(find.text('Merhaba Elif'), findsOneWidget);
    expect(find.text(AppStrings.offlineHomeNotice), findsNothing);
  });
}
