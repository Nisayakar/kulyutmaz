const _foldedLetters = {
  'ç': 'c',
  'ğ': 'g',
  'ı': 'i',
  'ö': 'o',
  'ş': 's',
  'ü': 'u',
  'â': 'a',
  'î': 'i',
  'û': 'u',
};

final _whitespace = RegExp(r'\s+');
final _wordCharacter = RegExp(r'[a-z0-9]');

/// Metni Türkçe kurallarına göre küçük harfe çevirir ve sadeleştirir.
String foldText(String text) {
  var result = text
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('\u0307', '');
  for (final entry in _foldedLetters.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  return result.replaceAll(_whitespace, ' ').trim();
}

/// Anahtar kelime bir kelimenin başında geçiyorsa `true` döner.
/// [foldedText], [foldText] ile sadeleştirilmiş olmalıdır.
bool containsKeyword(String foldedText, String keyword) {
  final needle = foldText(keyword);
  if (needle.isEmpty) return false;

  var index = foldedText.indexOf(needle);
  while (index != -1) {
    if (index == 0 || !_wordCharacter.hasMatch(foldedText[index - 1])) {
      return true;
    }
    index = foldedText.indexOf(needle, index + 1);
  }
  return false;
}
