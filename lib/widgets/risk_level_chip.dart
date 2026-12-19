import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/risk_level.dart';

class RiskLevelChip extends StatelessWidget {
  const RiskLevelChip({super.key, required this.level});

  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      RiskLevel.low => AppColors.riskLow,
      RiskLevel.medium => AppColors.riskMedium,
      RiskLevel.high => AppColors.riskHigh,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        level.label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
