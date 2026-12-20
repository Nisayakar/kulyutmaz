import 'package:flutter/material.dart';

import '../core/theme/risk_colors.dart';
import '../models/campaign_status.dart';
import '../models/risk_level.dart';

class CampaignStatusChip extends StatelessWidget {
  const CampaignStatusChip({super.key, required this.status});

  final CampaignStatus status;

  @override
  Widget build(BuildContext context) {
    final color = riskLevelColor(context, switch (status) {
      CampaignStatus.pending => RiskLevel.medium,
      CampaignStatus.verified => RiskLevel.high,
      CampaignStatus.safe => RiskLevel.low,
    });

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
