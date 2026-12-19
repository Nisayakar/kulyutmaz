import 'package:flutter/material.dart';

import '../../models/risk_level.dart';

class RiskColors extends ThemeExtension<RiskColors> {
  const RiskColors({
    required this.low,
    required this.medium,
    required this.high,
  });

  static const light = RiskColors(
    low: Color(0xFF15803D),
    medium: Color(0xFFA16207),
    high: Color(0xFFB91C1C),
  );

  static const dark = RiskColors(
    low: Color(0xFF4ADE80),
    medium: Color(0xFFFACC15),
    high: Color(0xFFF87171),
  );

  final Color low;
  final Color medium;
  final Color high;

  @override
  RiskColors copyWith({Color? low, Color? medium, Color? high}) => RiskColors(
    low: low ?? this.low,
    medium: medium ?? this.medium,
    high: high ?? this.high,
  );

  @override
  RiskColors lerp(ThemeExtension<RiskColors>? other, double t) {
    if (other is! RiskColors) return this;
    return RiskColors(
      low: Color.lerp(low, other.low, t)!,
      medium: Color.lerp(medium, other.medium, t)!,
      high: Color.lerp(high, other.high, t)!,
    );
  }
}

/// Uygulamadaki tüm risk renkleri bu fonksiyondan alınır.
Color riskLevelColor(BuildContext context, RiskLevel level) {
  final colors = Theme.of(context).extension<RiskColors>()!;
  return switch (level) {
    RiskLevel.low => colors.low,
    RiskLevel.medium => colors.medium,
    RiskLevel.high => colors.high,
  };
}
