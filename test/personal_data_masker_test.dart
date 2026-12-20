import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/personal_data_masker.dart';

import 'fixtures/demo_messages.dart';
import 'fixtures/detection_test_set.dart';

String _case(int number) => detectionTestSet[number - 1].message;

void _expectMask(String input, String expected, Map<MaskType, int> counts) {
  final result = maskPersonalData(input);
  expect(result.text, expected);
  expect(result.counts, counts);
  expect(result.total, counts.values.fold(0, (sum, count) => sum + count));
}

void main() {
  test('26. mesaj: isim ve telefon', () {
    _expectMask(
      _case(26),
      "Sn. [İSİM], randevunuz yarın saat 10:30'dadır. İptal için [TELEFON] numarasını arayın.",
      {MaskType.name: 1, MaskType.phone: 1},
    );
  });

  test('27. mesaj: bitişik hitap', () {
    _expectMask(_case(27), 'Sn.[İSİM] hanım, Hepsiburada siparişiniz yolda.', {
      MaskType.name: 1,
    });
  });

  test('2. mesaj: hitaptan sonraki kelime', () {
    _expectMask(_case(2), _case(2).replaceFirst('müşterimiz', '[İSİM]'), {
      MaskType.name: 1,
    });
  });

  test('IBAN, TC kimlik, kart ve telefon', () {
    _expectMask(
      'Borcunuzu TR12 0006 1005 1978 6457 8413 26 hesabına yatırın. TC: 12345678901, kart 4543 1234 5678 9012, tel +90 532 123 45 67',
      'Borcunuzu [IBAN] hesabına yatırın. TC: [TCKN], kart [KART], tel [TELEFON]',
      {
        MaskType.iban: 1,
        MaskType.nationalId: 1,
        MaskType.card: 1,
        MaskType.phone: 1,
      },
    );
  });

  test('kısa sayılar maskelenmez', () {
    _expectMask(
      'Bilgi için 05321234567 arayın. Kod: 482913. Tutar 2.450 TL. Takip 1234567',
      'Bilgi için [TELEFON] arayın. Kod: 482913. Tutar 2.450 TL. Takip 1234567',
      {MaskType.phone: 1},
    );
  });

  test('büyük harfli ad ve soyad', () {
    _expectMask(
      'SAYIN AHMET YILMAZ, HESABINIZ ASKIYA ALINDI',
      'SAYIN [İSİM], HESABINIZ ASKIYA ALINDI',
      {MaskType.name: 1},
    );
  });

  test('iki ad ve soyad tek işarette gizlenir', () {
    _expectMask(
      'Sayın Ahmet Can Yılmaz, kargonuz yolda.',
      'Sayın [İSİM], kargonuz yolda.',
      {MaskType.name: 1},
    );
  });

  test('hitap, sıfat, ad ve soyad tek işarette gizlenir', () {
    _expectMask(
      'Sayın Müşterimiz Ahmet Yılmaz, borcunuz var.',
      'Sayın [İSİM], borcunuz var.',
      {MaskType.name: 1},
    );
  });

  test('linkteki sayı maskelenmez', () {
    _expectMask(
      'IBAN: TR120006100519786457841326 ve link https://site.xyz/12345678901',
      'IBAN: [IBAN] ve link https://site.xyz/12345678901',
      {MaskType.iban: 1},
    );
  });

  test('1. mesaj değişmez', () {
    _expectMask(_case(1), _case(1), {});
  });

  test('Demo A', () {
    _expectMask(demoA, demoAMasked, {MaskType.name: 1, MaskType.phone: 1});
  });
}
