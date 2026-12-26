/// Türkçe kurallarına göre büyük harfe çevirir ('i' → 'İ', 'ı' → 'I').
String toTurkishUpperCase(String text) =>
    text.replaceAll('i', 'İ').toUpperCase();
