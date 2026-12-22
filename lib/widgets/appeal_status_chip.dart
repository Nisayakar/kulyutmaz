import 'package:flutter/material.dart';

import '../models/appeal_status.dart';
import '../models/risk_level.dart';
import 'status_chip.dart';

class AppealStatusChip extends StatelessWidget {
  const AppealStatusChip({super.key, required this.status});

  final AppealStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: status.label,
      tone: switch (status) {
        AppealStatus.open => RiskLevel.medium,
        AppealStatus.accepted => RiskLevel.low,
        AppealStatus.rejected => RiskLevel.high,
      },
    );
  }
}
