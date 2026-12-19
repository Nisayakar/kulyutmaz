import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/risk_colors.dart';
import '../core/utils/points_formatter.dart';
import '../models/risk_level.dart';
import '../models/rule_hit.dart';

class RuleHitTile extends StatelessWidget {
  const RuleHitTile({super.key, required this.hit});

  final RuleHit hit;

  @override
  Widget build(BuildContext context) {
    final level = hit.points < 0 ? RiskLevel.low : RiskLevel.high;

    return Card(
      child: ListTile(
        title: Text(hit.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hit.description),
            Text('${AppStrings.evidenceLabel}: ${hit.evidence}'),
          ],
        ),
        trailing: Text(
          formatPoints(hit.points),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: riskLevelColor(context, level),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
