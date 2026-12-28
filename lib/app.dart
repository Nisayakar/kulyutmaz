import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/analysis_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sms_protection_provider.dart';

class KulyutmazApp extends ConsumerStatefulWidget {
  const KulyutmazApp({super.key});

  @override
  ConsumerState<KulyutmazApp> createState() => _KulyutmazAppState();
}

class _KulyutmazAppState extends ConsumerState<KulyutmazApp> {
  StreamSubscription<String>? _sharedTextSubscription;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // Arka planda eklenen analizler ve bildirimler dönünce görünsün.
    _lifecycleListener = AppLifecycleListener(
      onResume: () => ref
        ..invalidate(analysisHistoryProvider)
        ..invalidate(notificationsProvider)
        ..invalidate(unreadNotificationCountProvider)
        // İnternetsizken yapılamayan token kaydı yeniden denenir.
        ..invalidate(pushRegistrationProvider),
    );
    _listenNotificationTaps();
    _listenSharedText();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _sharedTextSubscription?.cancel();
    super.dispose();
  }

  Future<void> _listenNotificationTaps() async {
    final service = ref.read(riskNotificationServiceProvider);
    final pending = ref.read(pendingResultIdProvider.notifier);
    try {
      await service.initialize(onTap: pending.set);
      final launchId = await service.launchResultId();
      if (launchId != null) pending.set(launchId);
    } catch (error) {
      debugPrint('Bildirim servisi başlatılamadı: $error');
    }
  }

  Future<void> _listenSharedText() async {
    final service = ref.read(sharedTextServiceProvider);
    final pending = ref.read(pendingSharedTextProvider.notifier);
    try {
      _sharedTextSubscription = service.textStream().listen(
        pending.set,
        onError: (Object _) {},
      );
      final initial = await service.initialText();
      if (initial != null) pending.set(initial);
    } catch (_) {
      // Paylaşılan metin içeriği log'a yazılmaz.
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(notificationRealtimeProvider);
    ref.watch(pushRegistrationProvider);
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
