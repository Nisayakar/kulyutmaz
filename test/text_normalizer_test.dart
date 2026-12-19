import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/text_normalizer.dart';

void main() {
  test('foldText Türkçe metni sadeleştirir', () {
    expect(foldText('İCRA  ÖDEME IŞIK'), 'icra odeme isik');
  });

  test('containsKeyword yalnızca kelime başında arar', () {
    const cases = [
      ('ödemezseniz', 'ödeme', true),
      ('blogödeme', 'ödeme', false),
      ('ücretsiz', 'ücreti', false),
      ('gümrük ücretini', 'ücreti', true),
      ('ACİLEN', 'acil', true),
      ('kart  bilgileri', 'kart bilgi', true),
    ];
    for (final (text, keyword, expected) in cases) {
      expect(
        containsKeyword(foldText(text), keyword),
        expected,
        reason: '$text / $keyword',
      );
    }
  });
}
