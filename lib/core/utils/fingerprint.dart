import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'link_extractor.dart';
import 'text_normalizer.dart';

final _numberPattern = RegExp(r'\d+(?:[.,]\d+)*');
final _otherCharPattern = RegExp(r'[^a-z<>\[\] ]');
final _spacesPattern = RegExp(r' +');

/// Maskelenmiş metinden, değişken kısımları atılmış şablonu çıkarır.
String buildSkeleton(String maskedText) {
  final buffer = StringBuffer();
  var position = 0;
  for (final link in extractLinks(maskedText)) {
    buffer
      ..write(maskedText.substring(position, link.start))
      ..write(' <link> ');
    position = link.end;
  }
  buffer.write(maskedText.substring(position));

  return foldText(buffer.toString())
      .replaceAll(_numberPattern, '<sayi>')
      .replaceAll(_otherCharPattern, ' ')
      .replaceAll(_spacesPattern, ' ')
      .trim();
}

String fingerprintHash(String skeleton) =>
    sha256.convert(utf8.encode(skeleton)).toString();
