import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'app_settings_store.dart';
import 'push_messages.dart';
import 'push_store.dart';
import 'risk_notification_service.dart';

/// Uygulama kapalı veya arka plandayken gelen push mesajını gösterir.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  try {
    DartPluginRegistrant.ensureInitialized();
    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Zaten başlatılmış olabilir.
    }
    final service = RiskNotificationService();
    await service.initialize();
    await handlePushData(
      message.data,
      store: PushStore(),
      settings: AppSettingsStore(),
      notifier: service,
    );
  } catch (_) {
    // Arka planda hata gösterilecek bir yer yoktur.
  }
}
