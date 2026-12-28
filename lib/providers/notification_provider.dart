import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_notification.dart';
import '../models/app_notification_type.dart';
import '../repositories/notification_repository.dart';
import '../services/push_messages.dart';
import '../services/push_service.dart';
import 'auth_provider.dart';
import 'family_provider.dart';
import 'push_provider.dart';
import 'settings_provider.dart';
import 'sms_protection_provider.dart';
import 'supabase_provider.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(supabaseClientProvider)),
);

final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>(
  (ref) => ref.watch(notificationRepositoryProvider).fetchNotifications(),
  retry: (retryCount, error) => null,
);

final unreadNotificationCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(notificationRepositoryProvider).countUnread(),
  retry: (retryCount, error) => null,
);

/// Oturum açıkken yeni bildirimleri dinler; çıkışta dinlemeyi kapatır.
final notificationRealtimeProvider = Provider<void>((ref) {
  // Oturum yenilemelerinde abonelik yeniden kurulmaz.
  final userId = ref.watch(
    authStateProvider.select((state) => state.value?.session?.user.id),
  );
  if (userId == null) return;
  final repository = ref.watch(notificationRepositoryProvider);
  final channel = repository.subscribeToNew(
    userId,
    (notification) => unawaited(_onIncoming(ref, notification)),
  );
  ref.onDispose(() => repository.unsubscribe(channel));
  unawaited(_askNotificationPermissionOnce(ref));
});

/// Giriş yapan kullanıcı için telefonun FCM token'ını kaydeder; uygulama
/// açıkken gelen push mesajlarını gösterir.
final pushRegistrationProvider = Provider<void>((ref) {
  final push = ref.watch(pushServiceProvider);
  if (push == null) return;
  final userId = ref.watch(
    authStateProvider.select((state) => state.value?.session?.user.id),
  );
  if (userId == null) return;
  final enabled = ref.watch(accountNotificationsProvider).value;
  if (enabled == null) return;
  if (!enabled) {
    unawaited(_unregisterDevice(ref));
    return;
  }
  final tokens = push.onTokenRefresh.listen(
    (token) => unawaited(_saveToken(ref, token)),
    onError: (Object _) {},
  );
  final messages = push.onForegroundMessage.listen(
    (data) => unawaited(_showPush(ref, data)),
    onError: (Object _) {},
  );
  ref.onDispose(() {
    unawaited(tokens.cancel());
    unawaited(messages.cancel());
  });
  unawaited(_registerDevice(ref, push, userId));
});

Future<void> _registerDevice(Ref ref, PushService push, String userId) async {
  try {
    await ref.read(pushStoreProvider).setUserId(userId);
    final token = await push.getToken();
    // Beklerken çıkış yapıldıysa veya ayar kapatıldıysa kayıt yapılmaz.
    if (!ref.mounted || token == null || token.isEmpty) return;
    await _saveToken(ref, token);
  } catch (_) {
    // Kayıt, uygulama yeniden açıldığında veya öne geldiğinde denenir.
  }
}

Future<void> _saveToken(Ref ref, String token) async {
  try {
    final store = ref.read(pushStoreProvider);
    await ref.read(pushRepositoryProvider).register(token);
    await store.setToken(token);
  } catch (_) {
    // Kayıt, uygulama yeniden açıldığında veya öne geldiğinde denenir.
  }
}

Future<void> _unregisterDevice(Ref ref) async {
  try {
    final store = ref.read(pushStoreProvider);
    final repository = ref.read(pushRepositoryProvider);
    final token = await store.token();
    // Önce cihaz temizlenir: sunucuya ulaşılamasa da bildirim gösterilmez.
    await store.clear();
    if (token != null) await repository.unregister(token);
  } catch (_) {
    // Cihazda hesap kaydı kalmadığı için gelen mesaj gösterilmez.
  }
}

Future<void> _showPush(Ref ref, Map<String, dynamic> data) => handlePushData(
  data,
  store: ref.read(pushStoreProvider),
  settings: ref.read(appSettingsStoreProvider),
  notifier: ref.read(riskNotificationServiceProvider),
);

Future<void> _onIncoming(Ref ref, AppNotification notification) async {
  try {
    ref
      ..invalidate(notificationsProvider)
      ..invalidate(unreadNotificationCountProvider);
    if (notification.type == AppNotificationType.roleChanged) {
      ref.invalidate(roleStateProvider);
    }
    if (notification.type == AppNotificationType.familyAlert) {
      ref
        ..invalidate(receivedFamilyAlertsProvider)
        ..invalidate(unreadFamilyAlertCountProvider);
    }
    final service = ref.read(riskNotificationServiceProvider);
    if (await ref
        .read(appSettingsStoreProvider)
        .accountNotificationsEnabled()) {
      await service.showAccountNotification(notification);
    }
  } catch (_) {
    // Bildirim gösterilemese de uygulama içi listede görünür.
  }
}

Future<void> _askNotificationPermissionOnce(Ref ref) async {
  try {
    final store = ref.read(appSettingsStoreProvider);
    final permissions = ref.read(permissionServiceProvider);
    if (!await store.accountNotificationsEnabled()) return;
    if (await store.notificationPermissionAsked()) return;
    await store.setNotificationPermissionAsked(true);
    await permissions.requestNotification();
  } catch (_) {
    // İzin sorulamazsa Ayarlar ekranından yeniden istenebilir.
  }
}
