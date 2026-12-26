/// Addaki ilk ve son kelimenin Türkçe büyük baş harfleri; boşsa `?`.
String initialsOf(String fullName) {
  final words = _wordsOf(fullName);
  if (words.isEmpty) return '?';
  final first = _initial(words.first);
  return words.length == 1 ? first : '$first${_initial(words.last)}';
}

/// Addaki ilk kelime.
String firstNameOf(String fullName) => _wordsOf(fullName).firstOrNull ?? '';

List<String> _wordsOf(String text) =>
    text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();

String _initial(String word) {
  final letter = String.fromCharCode(word.runes.first);
  return letter == 'i' ? 'İ' : letter.toUpperCase();
}
