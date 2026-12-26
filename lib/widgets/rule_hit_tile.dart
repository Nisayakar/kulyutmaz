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
    final textTheme = Theme.of(context).textTheme;
    final raisesRisk = hit.points > 0;
    final level = raisesRisk ? RiskLevel.high : RiskLevel.low;
    final color = riskLevelColor(context, level);

    return Card(
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: riskLevelContainerColor(context, level),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            raisesRisk ? Icons.warning_amber_rounded : Icons.check_rounded,
            size: 20,
            color: color,
          ),
        ),
        title: Text(
          hit.name,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hit.description),
            Text('${AppStrings.evidenceLabel}: ${hit.evidence}'),
          ],
        ),
        trailing: Text(
          formatPoints(hit.points),
          style: textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
