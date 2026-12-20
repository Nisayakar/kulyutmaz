import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/link_extractor.dart';

/// Her link `(host, isHttp, isIp)` olarak beklenir.
const _cases = <String, List<(String, bool, bool)>>{
  'Detay: www.ornek.com.tr/a?b=1).': [('www.ornek.com.tr', false, false)],
  'http://ptt.gov.tr.': [('ptt.gov.tr', true, false)],
  'info@ptt.gov.tr': [],
  '192.168.1.1': [],
  'HTTPS://Bit.Ly/AbC': [('bit.ly', false, false)],
  'Sn.Ayşe': [],
  '2.450 TL': [],
  'ptt-kargo.xyz,devam': [('ptt-kargo.xyz', false, false)],
  'https://185.22.14.9:8080/x': [('185.22.14.9', false, true)],
  'bit.ly/abc t.co/x': [('bit.ly', false, false), ('t.co', false, false)],
};

void main() {
  for (final MapEntry(key: text, value: expected) in _cases.entries) {
    test(text, () {
      final links = extractLinks(text);
      expect([
        for (final link in links) (link.host, link.isHttp, link.isIp),
      ], expected);
    });
  }

  test('linkin metindeki konumu', () {
    final link = extractLinks('Takip: https://ptt.gov.tr/x').single;
    expect((link.start, link.end), (7, 27));
  });
}
