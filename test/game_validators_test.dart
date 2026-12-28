import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/utils/validators.dart';

String? _domain(String value) =>
    Validators.gameDomain(value, officialDomains: {'ptt.gov.tr'});

void main() {
  test('adres', () {
    expect(_domain('ptt-kargo.com'), isNull);
    expect(_domain('  PTT-Kargo.COM '), isNull);
    for (final value in [
      '',
      'a.b',
      'ptt kargo.com',
      'şube.com',
      '-ptt.com',
      'ptt.com-',
      '${'a' * 77}.com',
    ]) {
      expect(_domain(value), AppStrings.gameDomainInvalid, reason: value);
    }
    expect(_domain('PTT.gov.tr'), AppStrings.gameDomainOfficial);
  });

  test('hileli kısım', () {
    expect(Validators.gameTrick('-kargo', 'PTT-kargo.com'), isNull);
    for (final value in ['', 'banka', 'a' * 41]) {
      expect(
        Validators.gameTrick(value, 'ptt-kargo.com'),
        AppStrings.gameTrickInvalid,
      );
    }
  });

  test('açıklama', () {
    expect(Validators.gameReason('a' * 10), isNull);
    expect(Validators.gameReason('a' * 160), isNull);
    expect(Validators.gameReason('a' * 9), AppStrings.gameReasonInvalid);
    expect(Validators.gameReason('a' * 161), AppStrings.gameReasonInvalid);
  });
}
