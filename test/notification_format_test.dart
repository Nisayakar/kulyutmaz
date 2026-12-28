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

  test('bildirim numarası UUID metninden hesaplanır', () {
    const first = '1f0e8a2c-5b1d-4c3e-9a7f-0123456789ab';
    const second = 'a9c4d7e1-2222-4c3e-9a7f-0123456789ab';

    expect(notificationDisplayId(first), 0x1f0e8a2c);
    expect(notificationDisplayId(first), notificationDisplayId(first));
    expect(notificationDisplayId(second), 0xa9c4d7e1 & 0x7fffffff);
    expect(notificationDisplayId('abc'), isNonNegative);
    expect(notificationDisplayId('bozuk-metin-değeri'), isNonNegative);
  });

  test('eşik metni', () {
    expect(thresholdLabel(40), 'Orta ve yüksek risk (40+)');
    expect(thresholdLabel(60), 'Önerilen (60+)');
    expect(thresholdLabel(70), 'Yalnızca yüksek risk (70+)');
  });
}
