import '../core/constants/app_strings.dart';
import '../core/utils/text_normalizer.dart';

const _maxQueryLength = 100;
final _whitespace = RegExp(r'\s');
final _whitespaceRun = RegExp(r'\s+');
final _leadingDots = RegExp(r'^\.+');
final _tldPattern = RegExp(r'^[a-z0-9]+$');

/// Türkçe kurallarına göre küçük harf: 'İ' → 'i', 'I' → 'ı', sonra
/// toLowerCase; baş/son boşluk silinir. Yalnızca anahtar kelimelerde
/// kullanılır; alan adı ve uzantılarda kullanılmaz.
String turkishLower(String value) =>
    value.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase().trim();

/// foldText ile sadeleştirir; 2 karakterden kısaysa null, 100'den uzunsa ilk
/// 100 karakter (trim).
String? normalizeSearchQuery(String raw) {
  var query = foldText(raw);
  if (query.length > _maxQueryLength) {
    query = query.substring(0, _maxQueryLength).trim();
  }
  return query.length < 2 ? null : query;
}

/// `phrase`: Kül'ün örnek sorusu.
enum ListItemKind { keyword, domain, tld, phrase }

/// Parametre anahtarından öğe türü.
ListItemKind listItemKindForKey(String key) => switch (key) {
  'domains' => ListItemKind.domain,
  'tlds' => ListItemKind.tld,
  _ => ListItemKind.keyword,
};

/// Öğeyi normalleştirir ve doğrular. Geçerliyse value dolu, değilse error dolu.
({String? value, String? error}) normalizeListItem(
  String raw,
  ListItemKind kind,
) {
  // Örnek soruda harf büyüklüğü korunur.
  if (kind == ListItemKind.phrase) {
    final phrase = raw.trim().replaceAll(_whitespaceRun, ' ');
    return phrase.length < 3 || phrase.length > 120
        ? (value: null, error: AppStrings.adminItemLength(3, 120))
        : (value: phrase, error: null);
  }

  // Alan adı ve uzantıda Türkçe kural 'I' harfini 'ı' yapıp eşleşmeyi bozar.
  final value = kind == ListItemKind.keyword
      ? turkishLower(raw)
      : raw.trim().toLowerCase().replaceFirst(_leadingDots, '');

  final maxLength = kind == ListItemKind.keyword ? 40 : 60;
  String? error;
  if (value.length < 2 || value.length > maxLength) {
    error = AppStrings.adminItemLength(2, maxLength);
  } else if (kind != ListItemKind.keyword && value.contains(_whitespace)) {
    error = AppStrings.adminItemHasSpace;
  } else if (kind == ListItemKind.domain && !value.contains('.')) {
    error = AppStrings.adminItemInvalidDomain;
  } else if (kind == ListItemKind.tld && !_tldPattern.hasMatch(value)) {
    error = AppStrings.adminItemInvalidTld;
  }

  return error == null
      ? (value: value, error: null)
      : (value: null, error: error);
}

/// Listeye öğe ekler: geçersiz, tekrar eden veya liste doluysa error döner.
({List<String>? items, String? error}) addListItem(
  List<String> items,
  String raw,
  ListItemKind kind, {
  int maxItems = 200,
}) {
  final (:value, :error) = normalizeListItem(raw, kind);
  if (value == null) return (items: null, error: error);
  // Örnek sorularda "Merhaba" ile "merhaba" aynı sayılır.
  final isDuplicate = kind == ListItemKind.phrase
      ? items.any((item) => foldText(item) == foldText(value))
      : items.contains(value);
  if (isDuplicate) {
    return (items: null, error: AppStrings.adminItemDuplicate);
  }
  if (items.length >= maxItems) {
    return (items: null, error: AppStrings.adminItemLimit(maxItems));
  }
  return (items: [...items, value], error: null);
}

/// Değeri metin listesi olan parametre anahtarları, sırası korunarak.
List<String> editableParameterKeys(Map<String, dynamic> parameters) => [
  for (final MapEntry(:key, :value) in parameters.entries)
    if (value is List && value.every((item) => item is String)) key,
];

/// Parametre anahtarının Türkçe etiketi.
String parameterLabel(String key) => switch (key) {
  'keywords' => AppStrings.adminKeywordsParameter,
  'domains' => AppStrings.adminDomainsParameter,
  'tlds' => AppStrings.adminTldsParameter,
  _ => key,
};
