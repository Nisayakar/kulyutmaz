import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/kul_chat.dart';
import 'package:kulyutmaz/services/kul_ai_payload.dart';

void main() {
  test('ad büyük-küçük harfe bakmadan ve tam kelime olarak gizlenir', () {
    expect(
      kulAiQuestion("Elif, elif, ELİF, Elif'in; Elifnur", firstName: 'Elif'),
      "{ad}, {ad}, {ad}, {ad}'in; Elifnur",
    );
    expect(kulAiQuestion('ilker ve İLKER', firstName: 'İlker'), '{ad} ve {ad}');
    expect(kulAiQuestion('Elif', firstName: null), 'Elif');
    expect(kulAiQuestion('Elif', firstName: ''), 'Elif');
  });

  test('telefon ve IBAN gizlenir, sayısı doğrudur', () {
    const question =
        'Numaram 0532 123 45 67, IBAN TR12 0006 4000 0011 2345 6789 01';

    expect(
      kulAiQuestion(question, firstName: 'Elif'),
      'Numaram [TELEFON], IBAN [IBAN]',
    );
    expect(kulAiMaskedCount(question, firstName: 'Elif'), 2);
    expect(kulAiMaskedCount('Elif selam', firstName: 'Elif'), 0);
  });

  test('geçmiş son 6 mesajdır, eskiden yeniye ve 600 karaktere kırpılır', () {
    final history = kulAiHistory([
      for (var i = 0; i < 7; i++)
        KulChatMessage(id: i, fromUser: i.isOdd, text: 'mesaj $i Elif'),
      KulChatMessage(id: 7, fromUser: false, text: 'a' * 700),
    ], firstName: 'Elif');

    expect(history, hasLength(6));
    expect(history.first.text, 'mesaj 2 {ad}');
    expect(history.first.fromUser, isFalse);
    expect(history[1].fromUser, isTrue);
    expect(history.last.text, 'a' * 600);
  });
}
