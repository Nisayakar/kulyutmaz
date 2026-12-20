import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/fingerprint.dart';
import 'package:kulyutmaz/core/utils/personal_data_masker.dart';

import 'fixtures/demo_messages.dart';
import 'fixtures/detection_test_set.dart';

String _case(int number) => detectionTestSet[number - 1].message;

String _hash(String text) => fingerprintHash(buildSkeleton(text));

void main() {
  test('1, 9 ve 4. mesajların şablonu', () {
    expect(
      buildSkeleton(_case(1)),
      'ptt kargonuz adres bilgisi eksik oldugu icin teslim edilemedi <sayi> saat icinde adresinizi guncelleyin <link>',
    );
    expect(
      buildSkeleton(_case(9)),
      'son uyari hakkinizda icra takibi baslatilmistir <sayi> saat icinde odeme yapmazsaniz haciz islemi uygulanacaktir <link>',
    );
    expect(
      buildSkeleton(_case(4)),
      'hgs gecis ucretinizden <sayi> tl borcunuz bulunmaktadir odenmezse <sayi> kat ceza uygulanacaktir odeme <link>',
    );
  });

  test('Demo A, B ve C aynı şablonu verir', () {
    for (final message in [demoA, demoB, demoC]) {
      expect(buildSkeleton(maskPersonalData(message).text), demoSkeleton);
    }
  });

  test('1. mesajın özeti', () {
    expect(
      _hash(_case(1)),
      '80a8cf7926105306191b72b3983bc809b76ff5476d519af7894f6ce7ffed863f',
    );
  });

  test('saat ve link farkı özeti değiştirmez', () {
    final variant = _case(1)
        .replaceFirst('24', '12')
        .replaceFirst(
          'http://ptt-kargo-takip.xyz/tr',
          'https://ptt-teslimat.top',
        );
    expect(variant, isNot(_case(1)));
    expect(_hash(variant), _hash(_case(1)));
  });

  test('farklı mesajlar farklı özet verir', () {
    expect(_hash(_case(1)), isNot(_hash(_case(9))));
  });

  test('özet 64 karakterlik onaltılık metindir', () {
    expect(_hash(_case(1)), matches(RegExp(r'^[0-9a-f]{64}$')));
  });
}
