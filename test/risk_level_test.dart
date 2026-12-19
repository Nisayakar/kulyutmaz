import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/risk_level.dart';

void main() {
  test('fromScore sınır değerlerini doğru seviyeye çevirir', () {
    expect(RiskLevel.fromScore(0), RiskLevel.low);
    expect(RiskLevel.fromScore(39), RiskLevel.low);
    expect(RiskLevel.fromScore(40), RiskLevel.medium);
    expect(RiskLevel.fromScore(69), RiskLevel.medium);
    expect(RiskLevel.fromScore(70), RiskLevel.high);
    expect(RiskLevel.fromScore(100), RiskLevel.high);
  });

  test('fromCode kodları çevirir, bilinmeyende null döner', () {
    expect(RiskLevel.fromCode('low'), RiskLevel.low);
    expect(RiskLevel.fromCode('medium'), RiskLevel.medium);
    expect(RiskLevel.fromCode('high'), RiskLevel.high);
    expect(RiskLevel.fromCode('other'), isNull);
    expect(RiskLevel.fromCode(null), isNull);
  });
}
