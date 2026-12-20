import '../constants/app_strings.dart';
import 'link_extractor.dart';

enum MaskType {
  iban('[IBAN]', AppStrings.maskIban),
  card('[KART]', AppStrings.maskCard),
  nationalId('[TCKN]', AppStrings.maskNationalId),
  phone('[TELEFON]', AppStrings.maskPhone),
  name('[İSİM]', AppStrings.maskName);

  const MaskType(this.token, this.label);

  final String token;
  final String label;
}

class MaskResult {
  const MaskResult({required this.text, required this.counts});

  final String text;

  /// Yalnızca en az bir kez maskelenen türler.
  final Map<MaskType, int> counts;

  int get total => counts.values.fold(0, (sum, count) => sum + count);
}

/// Sıra önemlidir: uzun sayı dizileri kısa desenlerden önce aranır.
final _patterns = <MaskType, RegExp>{
  MaskType.iban: RegExp(
    r'(?<![A-Za-z0-9])TR\d{2}(?: ?\d{4}){5} ?\d{2}(?!\d)',
    caseSensitive: false,
  ),
  MaskType.card: RegExp(r'(?<!\d)(?:\d[ -]?){12,18}\d(?!\d)'),
  MaskType.nationalId: RegExp(r'(?<!\d)[1-9]\d{10}(?!\d)'),
  MaskType.phone: RegExp(
    r'(?<!\d)(?:(?:\+|00)?90[ -]?)?(?:\(?0\)?[ -]?)?\(?[2-5]\d{2}\)?[ -]?\d{3}[ -]?\d{2}[ -]?\d{2}(?!\d)',
  ),
  MaskType.name: RegExp(
    r'(?<!\p{L})(Sayın|SAYIN|Sn\.|SN\.|Değerli|DEĞERLİ)(\s*)[^\s,.!?:;]+(?:\s+\p{Lu}[^\s,.!?:;]*){0,2}',
    unicode: true,
  ),
};

/// Kişisel verileri işaretlerle değiştirir; linkler olduğu gibi kalır.
MaskResult maskPersonalData(String text) {
  final counts = <MaskType, int>{};

  String maskSegment(String segment) {
    var masked = segment;
    for (final MapEntry(key: type, value: pattern) in _patterns.entries) {
      masked = masked.replaceAllMapped(pattern, (match) {
        counts[type] = (counts[type] ?? 0) + 1;
        // Hitap kalıbı ve ardındaki boşluk korunur.
        return type == MaskType.name
            ? '${match[1]}${match[2]}${type.token}'
            : type.token;
      });
    }
    return masked;
  }

  final buffer = StringBuffer();
  var position = 0;
  for (final link in extractLinks(text)) {
    buffer
      ..write(maskSegment(text.substring(position, link.start)))
      ..write(text.substring(link.start, link.end));
    position = link.end;
  }
  buffer.write(maskSegment(text.substring(position)));

  return MaskResult(text: buffer.toString(), counts: counts);
}
