import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/admin_input.dart';

void main() {
  test('turkishLower', () {
    expect(turkishLower('  İnönü '), 'inönü');
    expect(turkishLower('IŞIK'), 'ışık');
    expect(turkishLower('KARGO'), 'kargo');
  });

  test('normalizeSearchQuery', () {
    expect(normalizeSearchQuery('a'), isNull);
    expect(normalizeSearchQuery('  Şule Işık '), 'sule isik');
    expect(normalizeSearchQuery('a' * 150), 'a' * 100);
  });

  test('listItemKindForKey', () {
    expect(listItemKindForKey('domains'), ListItemKind.domain);
    expect(listItemKindForKey('tlds'), ListItemKind.tld);
    expect(listItemKindForKey('keywords'), ListItemKind.keyword);
  });

  test('normalizeListItem', () {
    String? value(String raw, ListItemKind kind) =>
        normalizeListItem(raw, kind).value;
    String? error(String raw, ListItemKind kind) =>
        normalizeListItem(raw, kind).error;

    expect(value('Son Gün', ListItemKind.keyword), 'son gün');
    expect(error('a', ListItemKind.keyword), 'Öğe 2–40 karakter olmalı.');
    expect(error('a' * 41, ListItemKind.keyword), isNotNull);
    expect(value('.Bit.LY', ListItemKind.domain), 'bit.ly');
    expect(value('BIT.LY', ListItemKind.domain), 'bit.ly');
    expect(value('INONU.EDU.TR', ListItemKind.domain), 'inonu.edu.tr');
    expect(error('bit ly', ListItemKind.domain), 'Boşluk kullanılamaz.');
    expect(error('bitly', ListItemKind.domain), 'Geçerli bir alan adı gir.');
    expect(value('.XYZ', ListItemKind.tld), 'xyz');
    expect(value('.ICU', ListItemKind.tld), 'icu');
    expect(error('x-y', ListItemKind.tld), 'Geçerli bir uzantı gir.');
  });

  test('addListItem', () {
    final items = ['ptt'];
    final added = addListItem(items, 'Kargo', ListItemKind.keyword);
    expect(added.items, ['ptt', 'kargo']);
    expect(items, ['ptt']);
    expect(
      addListItem(items, 'PTT', ListItemKind.keyword).error,
      'Bu öğe zaten listede.',
    );
    expect(
      addListItem(['aa', 'bb'], 'cc', ListItemKind.keyword, maxItems: 2).error,
      'En fazla 2 öğe eklenebilir.',
    );
  });

  test('editableParameterKeys', () {
    expect(
      editableParameterKeys({
        'keywords': ['a'],
        'x': 1,
        'tlds': <dynamic>[],
      }),
      ['keywords', 'tlds'],
    );
  });

  test('parameterLabel', () {
    expect(parameterLabel('keywords'), 'Anahtar kelimeler');
    expect(parameterLabel('domains'), 'Alan adları');
    expect(parameterLabel('tlds'), 'Uzantılar');
    expect(parameterLabel('other'), 'other');
  });

  test('phrase: boşluklar sadeleşir, harf büyüklüğü korunur', () {
    expect(
      normalizeListItem('  Ailemi   nasıl eklerim ', ListItemKind.phrase).value,
      'Ailemi nasıl eklerim',
    );
    expect(normalizeListItem('ab', ListItemKind.phrase).error, isNotNull);
    expect(
      normalizeListItem('a' * 121, ListItemKind.phrase).error,
      'Öğe 3–120 karakter olmalı.',
    );
    expect(
      addListItem(['Merhaba'], 'merhaba', ListItemKind.phrase).items,
      isNull,
    );
  });
}
