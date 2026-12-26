import 'app_notification_type.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.relatedId,
    required this.isRead,
    required this.createdAt,
  });

  /// Hem sorgu satırını hem Realtime kaydını okur.
  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        type: AppNotificationType.fromCode(json['type'] as String?),
        title: json['title'] as String,
        body: json['body'] as String,
        relatedId: json['related_id'] as String?,
        isRead: json['is_read'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );

  final String id;
  final AppNotificationType? type;
  final String title;
  final String body;
  final String? relatedId;
  final bool isRead;
  final DateTime createdAt;
}
