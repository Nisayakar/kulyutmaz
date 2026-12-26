import 'package:flutter/material.dart';

import '../core/theme/risk_colors.dart';
import '../models/risk_level.dart';

class ScoreBadge extends StatelessWidget {
  const ScoreBadge({super.key, required this.score, required this.level});

  final int score;
  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Risk puanı $score, ${level.label}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 52, minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: riskLevelContainerColor(context, level),
          borderRadius: BorderRadius.circular(12),
        ),
        // Çarpanlar rozetin satırın tamamına yayılmasını engeller.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            '${riskLevelSymbol(level)} $score',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: riskLevelColor(context, level),
            ),
          ),
        ),
      ),
    );
  }
}
