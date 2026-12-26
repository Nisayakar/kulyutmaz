import 'package:flutter/material.dart';

import '../core/theme/risk_colors.dart';
import '../models/risk_level.dart';

class RiskLevelChip extends StatelessWidget {
  const RiskLevelChip({super.key, required this.level});

  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: riskLevelContainerColor(context, level),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${riskLevelSymbol(level)} ${level.label}',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: riskLevelColor(context, level),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
