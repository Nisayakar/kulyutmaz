import 'package:flutter/material.dart';

import '../core/theme/risk_colors.dart';
import '../models/risk_level.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  final String label;
  final RiskLevel tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: riskLevelContainerColor(context, tone),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: riskLevelColor(context, tone),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
