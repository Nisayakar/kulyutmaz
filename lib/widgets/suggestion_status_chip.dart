import 'package:flutter/material.dart';

import '../models/risk_level.dart';
import '../models/suggestion_status.dart';
import 'status_chip.dart';

class SuggestionStatusChip extends StatelessWidget {
  const SuggestionStatusChip({super.key, required this.status});

  final SuggestionStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: status.label,
      tone: switch (status) {
        SuggestionStatus.pending => RiskLevel.medium,
        SuggestionStatus.approved => RiskLevel.low,
        SuggestionStatus.rejected => RiskLevel.high,
      },
    );
  }
}
