import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'providers/push_provider.dart';
import 'providers/settings_provider.dart';
import 'services/app_settings_store.dart';
import 'services/push_background.dart';
import 'services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await initializeDateFormatting('tr_TR');
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
    // Arka plandayken de bildirim alınabilmesi için bağlantı kesilmez.
    realtimeLifecycleOptions: const RealtimeLifecycleOptions.manual(),
  );
  PushService? push;
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    push = FirebasePushService();
  } catch (_) {
    // Firebase yoksa uygulama yalnızca Realtime bildirimleriyle çalışır.
  }
  final themeMode = await AppSettingsStore().themeMode();
  runApp(
    ProviderScope(
      overrides: [
        initialThemeModeProvider.overrideWithValue(themeMode),
        if (push != null) pushServiceProvider.overrideWithValue(push),
      ],
      child: const KulyutmazApp(),
    ),
  );
}
