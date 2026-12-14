import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kulyutmaz/core/utils/date_formatter.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  test('tarih ve saati Türkçe biçimlendirir', () {
    expect(
      formatDateTime(DateTime(2026, 12, 14, 17, 30)),
      '14 Aralık 2026 17:30',
    );
  });
}
