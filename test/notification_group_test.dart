import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/date_formatter.dart';

void main() {
  final now = DateTime(2026, 12, 26, 14);
  String label(DateTime createdAt) => notificationGroupLabel(createdAt, now);

  test('gün yaşına göre gruplanır', () {
    expect(label(DateTime(2026, 12, 26, 9)), 'Bugün');
    expect(label(DateTime(2026, 12, 25, 23, 59)), 'Dün');
    expect(label(DateTime(2026, 12, 21, 14)), 'Bu hafta');
    expect(label(DateTime(2026, 12, 16, 14)), 'Daha eski');
  });

  test('gece yarısı sınırı takvim gününe göredir', () {
    final midnight = DateTime(2026, 12, 26);

    expect(notificationGroupLabel(midnight, now), 'Bugün');
    expect(
      notificationGroupLabel(DateTime(2026, 12, 25, 23, 59), midnight),
      'Dün',
    );
    expect(label(DateTime(2026, 12, 20)), 'Bu hafta');
    expect(label(DateTime(2026, 12, 19, 23, 59)), 'Daha eski');
  });
}
