import '../core/utils/personal_data_masker.dart';
import '../core/utils/turkish_case.dart';
import '../models/kul_chat.dart';
import 'kul_ai_service.dart';

const _maxHistory = 6;
const _maxHistoryText = 600;

/// Yapay zekâya gönderilecek soru; ad ve kişisel bilgiler gizlenmiştir.
String kulAiQuestion(String question, {required String? firstName}) =>
    _mask(question, firstName).text;

/// Soruda gizlenen kişisel bilgi sayısı (ad hariç).
int kulAiMaskedCount(String question, {required String? firstName}) =>
    _mask(question, firstName).total;

/// Sorudan önceki son mesajlar, eskiden yeniye.
List<KulAiTurn> kulAiHistory(
  List<KulChatMessage> messages, {
  required String? firstName,
}) => [
  for (final message in messages.skip(
    messages.length > _maxHistory ? messages.length - _maxHistory : 0,
  ))
    KulAiTurn(
      fromUser: message.fromUser,
      text: _clip(_mask(message.text, firstName).text),
    ),
];

MaskResult _mask(String text, String? firstName) =>
    maskPersonalData(_hideName(text, firstName));

/// Adı tam kelime olarak, büyük-küçük harfe bakmadan `{ad}` yapar.
String _hideName(String text, String? firstName) {
  if (firstName == null || firstName.isEmpty) return text;
  // `caseSensitive: false` Türkçedeki İ/i ve I/ı çiftlerini eşleştirmez.
  final name = [
    for (final rune in firstName.runes) _anyCase(String.fromCharCode(rune)),
  ].join();
  return text.replaceAll(
    RegExp('(?<![\\p{L}\\p{N}])$name(?![\\p{L}\\p{N}])', unicode: true),
    '{ad}',
  );
}

String _anyCase(String letter) {
  final forms = {
    letter,
    letter.toLowerCase(),
    letter.toUpperCase(),
    toTurkishUpperCase(letter),
    if (letter == 'I') 'ı',
    if (letter == 'İ') 'i',
  }.where((form) => form.length == 1).map(RegExp.escape).toList();
  return forms.length == 1 ? forms.single : '(?:${forms.join('|')})';
}

String _clip(String text) =>
    text.length > _maxHistoryText ? text.substring(0, _maxHistoryText) : text;
