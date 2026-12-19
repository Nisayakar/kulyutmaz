import '../constants/analysis_constants.dart';

/// Baştaki ve sondaki boşlukları siler, metni üst sınıra kısaltır.
String prepareMessageText(String text) {
  final trimmed = text.trim();
  if (trimmed.length <= maxMessageLength) return trimmed;
  // Emoji gibi iki birimlik bir karakter ortadan bölünmemeli.
  final last = trimmed.codeUnitAt(maxMessageLength - 1);
  final splitsPair = last >= 0xD800 && last <= 0xDBFF;
  return trimmed.substring(0, maxMessageLength - (splitsPair ? 1 : 0));
}
