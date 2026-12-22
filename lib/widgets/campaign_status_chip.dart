import 'package:flutter/material.dart';

import '../models/campaign_status.dart';
import '../models/risk_level.dart';
import 'status_chip.dart';

class CampaignStatusChip extends StatelessWidget {
  const CampaignStatusChip({super.key, required this.status});

  final CampaignStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: status.label,
      tone: switch (status) {
        CampaignStatus.pending => RiskLevel.medium,
        CampaignStatus.verified => RiskLevel.high,
        CampaignStatus.safe => RiskLevel.low,
      },
    );
  }
}
