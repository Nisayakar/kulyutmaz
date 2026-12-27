import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/kul_matcher.dart';

DateTime _at(int hour, [int minute = 0]) =>
    DateTime(2026, 12, 14, hour, minute);

void main() {
  test('kulGreeting saat aralıkları ve sınırlar', () {
    expect(kulGreeting(_at(4, 59)), 'İyi geceler');
    expect(kulGreeting(_at(5)), 'Günaydın');
    expect(kulGreeting(_at(10, 59)), 'Günaydın');
    expect(kulGreeting(_at(11)), 'İyi günler');
    expect(kulGreeting(_at(16, 59)), 'İyi günler');
    expect(kulGreeting(_at(17)), 'İyi akşamlar');
    expect(kulGreeting(_at(21, 59)), 'İyi akşamlar');
    expect(kulGreeting(_at(22)), 'İyi geceler');
  });

  test('kulFillTemplate ad ve selamı doldurur', () {
    expect(
      kulFillTemplate('{selam} {ad}!', firstName: 'Elif', now: _at(9)),
      'Günaydın Elif!',
    );
  });

  test('ad yokken önündeki boşluk da silinir', () {
    for (final name in [null, '']) {
      expect(
        kulFillTemplate('Merhaba {ad}!', firstName: name, now: _at(9)),
        'Merhaba!',
      );
      expect(
        kulFillTemplate('Sakin ol {ad}, {x}', firstName: name, now: _at(9)),
        'Sakin ol, {x}',
      );
    }
  });
}
