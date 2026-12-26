import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/date_formatter.dart';

void main() {
  test('gün, tarih ve ay yazılır', () {
    expect(formatHomeDate(DateTime(2026, 12, 26)), 'Cumartesi, 26 Aralık');
    expect(formatHomeDate(DateTime(2026, 12, 21)), 'Pazartesi, 21 Aralık');
    expect(formatHomeDate(DateTime(2027, 1, 1)), 'Cuma, 1 Ocak');
  });
}
