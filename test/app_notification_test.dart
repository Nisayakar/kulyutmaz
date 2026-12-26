import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/app_notification.dart';
import 'package:kulyutmaz/models/app_notification_type.dart';

void main() {
  Map<String, dynamic> row() => {
    'id': 'n1',
    'type': 'report_result',
    'title': 'İhbarın doğrulandı',
    'body': 'Metin',
    'related_id': 'c1',
    'is_read': true,
    'created_at': '2026-12-20T10:00:00Z',
  };

  test('tür kodu çevrilir', () {
    for (final type in AppNotificationType.values) {
      expect(AppNotificationType.fromCode(type.code), type);
    }
    expect(AppNotificationType.values, hasLength(5));
    expect(AppNotificationType.fromCode('x'), isNull);
    expect(AppNotificationType.fromCode(null), isNull);
  });

  test('tüm alanlar okunur', () {
    final notification = AppNotification.fromJson(row());
    expect(notification.id, 'n1');
    expect(notification.type, AppNotificationType.reportResult);
    expect(notification.title, 'İhbarın doğrulandı');
    expect(notification.body, 'Metin');
    expect(notification.relatedId, 'c1');
    expect(notification.isRead, isTrue);
    expect(notification.createdAt, DateTime.utc(2026, 12, 20, 10).toLocal());
  });

  test('eksik ve bilinmeyen alanlar', () {
    final json = row()
      ..['related_id'] = null
      ..['type'] = 'x'
      ..remove('is_read');
    final notification = AppNotification.fromJson(json);
    expect(notification.relatedId, isNull);
    expect(notification.type, isNull);
    expect(notification.isRead, isFalse);
  });
}
