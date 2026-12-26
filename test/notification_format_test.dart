import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/app_notification_type.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/services/notification_format.dart';

void main() {
  test('tür ve rol eşleşince hedef döner', () {
    expect(
      notificationTarget(AppNotificationType.reportResult, AppRole.user),
      '/home/reports',
    );
    expect(
      notificationTarget(AppNotificationType.appealResult, AppRole.user),
      '/home/reports?tab=appeals',
    );
    expect(
      notificationTarget(AppNotificationType.familyAlert, AppRole.familyViewer),
      '/family/alerts',
    );
    expect(
      notificationTarget(AppNotificationType.suggestionResult, AppRole.analyst),
      '/analyst/suggestions',
    );
  });

  test('eşleşmeyen durumlarda hedef yoktur', () {
    expect(
      notificationTarget(AppNotificationType.roleChanged, AppRole.user),
      isNull,
    );
    expect(
      notificationTarget(
        AppNotificationType.reportResult,
        AppRole.familyViewer,
      ),
      isNull,
    );
    expect(
      notificationTarget(AppNotificationType.familyAlert, AppRole.user),
      isNull,
    );
    expect(notificationTarget(null, AppRole.user), isNull);
  });

  test('rozet metni', () {
    expect(unreadBadgeLabel(1), '1');
    expect(unreadBadgeLabel(99), '99');
    expect(unreadBadgeLabel(100), '99+');
  });

  test('eşik metni', () {
    expect(thresholdLabel(40), 'Orta ve yüksek risk (40+)');
    expect(thresholdLabel(60), 'Önerilen (60+)');
    expect(thresholdLabel(70), 'Yalnızca yüksek risk (70+)');
  });
}
