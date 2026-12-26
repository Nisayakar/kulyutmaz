import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_notification.dart';
import '../models/app_notification_type.dart';
import '../repositories/notification_repository.dart';
import 'auth_provider.dart';
import 'family_provider.dart';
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
