import 'app_settings_store.dart';
import 'push_store.dart';
import 'risk_notification_service.dart';

/// FCM veri mesajından gösterilecek bildirim.
class PushMessage {
  const PushMessage({
    required this.id,
    required this.title,
    required this.body,
  });

  final String id;
  final String title;
  final String body;
}

/// FCM veri mesajından gösterilecek bildirim; gösterilmeyecekse null.
PushMessage? pushMessageToShow(
  Map<String, dynamic> data, {
  required String? currentUserId,
  required bool notificationsEnabled,
}) {
  if (!notificationsEnabled ||
      currentUserId == null ||
      data['user_id'] != currentUserId) {
    return null;
  }
  final id = data['notification_id'];
  final title = data['title'];
  final body = data['body'];
  if (id is! String || id.isEmpty) return null;
  if (title is! String || title.isEmpty) return null;
  if (body is! String || body.isEmpty) return null;
  return PushMessage(id: id, title: title, body: body);
}

/// Mesajı bu telefondaki hesaba aitse gösterir. Hata fırlatmaz.
Future<void> handlePushData(
  Map<String, dynamic> data, {
  required PushStore store,
  required AppSettingsStore settings,
  required RiskNotificationService notifier,
}) async {
  try {
    final message = pushMessageToShow(
      data,
      currentUserId: await store.userId(),
      notificationsEnabled: await settings.accountNotificationsEnabled(),
    );
    if (message == null) return;
    await notifier.showAccountMessage(
      id: message.id,
      title: message.title,
      body: message.body,
    );
  } catch (_) {
    // Bildirim gösterilemese de uygulama içi listede görünür.
  }
}
