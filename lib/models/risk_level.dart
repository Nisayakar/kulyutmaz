import '../core/constants/risk_constants.dart';

enum RiskLevel {
  low('low', 'Düşük risk'),
  medium('medium', 'Belirsiz'),
  high('high', 'Yüksek risk');

  const RiskLevel(this.code, this.label);

  final String code;
  final String label;

  static RiskLevel fromScore(int score) {
    if (score <= lowRiskMax) return RiskLevel.low;
    if (score <= mediumRiskMax) return RiskLevel.medium;
    return RiskLevel.high;
  }

  static RiskLevel? fromCode(String? code) {
    for (final level in RiskLevel.values) {
      if (level.code == code) return level;
    }
    return null;
  }
}
