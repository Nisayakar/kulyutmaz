import 'package:flutter/material.dart';

import '../core/theme/risk_colors.dart';
import '../models/risk_level.dart';

class ScoreBadge extends StatelessWidget {
  const ScoreBadge({super.key, required this.score, required this.level});

  final int score;
  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    final color = riskLevelColor(context, level);

    return CircleAvatar(
      radius: 22,
      backgroundColor: color.withValues(alpha: 0.12),
      child: Text(
        '$score',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
