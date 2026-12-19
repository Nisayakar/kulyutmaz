import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/message_text.dart';
import 'package:kulyutmaz/core/utils/validators.dart';

void main() {
  test('prepareMessageText boşlukları siler ve metni kısaltır', () {
    expect(prepareMessageText('  merhaba  '), 'merhaba');
    expect(prepareMessageText('a' * 2500).length, 2000);
    expect(prepareMessageText('   '), '');
  });

  test('prepareMessageText emojiyi ortadan bölmez', () {
    expect(prepareMessageText('${'a' * 1999}😀'), 'a' * 1999);
  });

  test('Validators.messageText', () {
    expect(Validators.messageText(''), 'Mesaj metni boş olamaz.');
    expect(Validators.messageText('   '), 'Mesaj metni boş olamaz.');
    expect(
      Validators.messageText('a' * 2001),
      'Mesaj en fazla 2000 karakter olabilir.',
    );
    expect(Validators.messageText('merhaba'), isNull);
  });
}
