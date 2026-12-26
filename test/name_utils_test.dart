import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/name_utils.dart';

void main() {
  test('ilk ve son kelimenin Türkçe büyük baş harfleri', () {
    expect(initialsOf('Elif Kavurga'), 'EK');
    expect(initialsOf('ilknur su ışık'), 'İI');
  });

  test('tek kelimede yalnızca ilk harf, boşta soru işareti', () {
    expect(initialsOf('Huri'), 'H');
    expect(initialsOf(''), '?');
    expect(initialsOf('   '), '?');
  });

  test('ilk ad', () {
    expect(firstNameOf('  Elif  Kavurga '), 'Elif');
    expect(firstNameOf(''), '');
  });
}
