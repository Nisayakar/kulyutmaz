import 'package:flutter/material.dart';

import '../../models/risk_level.dart';

class RiskColors extends ThemeExtension<RiskColors> {
  const RiskColors({
    required this.low,
    required this.medium,
    required this.high,
    required this.lowContainer,
    required this.mediumContainer,
    required this.highContainer,
  });

  static const light = RiskColors(
    low: Color(0xFF11643F),
    medium: Color(0xFF7A5200),
    high: Color(0xFFA3231B),
    lowContainer: Color(0xFFDDF3E8),
    mediumContainer: Color(0xFFFFF0C7),
    highContainer: Color(0xFFFFDCD8),
  );

  static const dark = RiskColors(
    low: Color(0xFF6FD49E),
    medium: Color(0xFFF3C04F),
    high: Color(0xFFFF8A7A),
    lowContainer: Color(0xFF1F3B2D),
    mediumContainer: Color(0xFF3D3218),
    highContainer: Color(0xFF4A2420),
  );

  /// Yazı, ikon ve halka renkleri.
  final Color low;
  final Color medium;
  final Color high;

  /// Etiket ve kutu zeminleri.
  final Color lowContainer;
  final Color mediumContainer;
  final Color highContainer;

  @override
  RiskColors copyWith({
    Color? low,
    Color? medium,
    Color? high,
    Color? lowContainer,
    Color? mediumContainer,
    Color? highContainer,
  }) => RiskColors(
    low: low ?? this.low,
    medium: medium ?? this.medium,
    high: high ?? this.high,
    lowContainer: lowContainer ?? this.lowContainer,
    mediumContainer: mediumContainer ?? this.mediumContainer,
    highContainer: highContainer ?? this.highContainer,
  );

  @override
  RiskColors lerp(ThemeExtension<RiskColors>? other, double t) {
    if (other is! RiskColors) return this;
    return RiskColors(
      low: Color.lerp(low, other.low, t)!,
      medium: Color.lerp(medium, other.medium, t)!,
      high: Color.lerp(high, other.high, t)!,
      lowContainer: Color.lerp(lowContainer, other.lowContainer, t)!,
      mediumContainer: Color.lerp(mediumContainer, other.mediumContainer, t)!,
      highContainer: Color.lerp(highContainer, other.highContainer, t)!,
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

/// Risk seviyesinin etiket ve kutu zemini rengi.
Color riskLevelContainerColor(BuildContext context, RiskLevel level) {
  final colors = Theme.of(context).extension<RiskColors>()!;
  return switch (level) {
    RiskLevel.low => colors.lowContainer,
    RiskLevel.medium => colors.mediumContainer,
    RiskLevel.high => colors.highContainer,
  };
}

/// Renk tek başına anlam taşımasın diye seviyenin şekli.
String riskLevelSymbol(RiskLevel level) => switch (level) {
  RiskLevel.low => '●',
  RiskLevel.medium => '▲',
  RiskLevel.high => '■',
};
