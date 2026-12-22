import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/my_appeal.dart';
import '../../widgets/appeal_status_chip.dart';
import '../../widgets/masked_text.dart';
import '../../widgets/score_badge.dart';
import 'report_messages.dart';

class AppealDetailSheet extends StatelessWidget {
  const AppealDetailSheet({super.key, required this.appeal});

  final MyAppeal appeal;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final note = appeal.resolutionNote;
    final resolvedAt = appeal.resolvedAt;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppealStatusChip(status: appeal.status),
                const Spacer(),
                ScoreBadge(score: appeal.riskScore, level: appeal.riskLevel),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              appealStatusExplanation(appeal.status),
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(AppStrings.appealReasonTitle, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Text(appeal.reason, style: textTheme.bodyMedium),
            const SizedBox(height: 16),
            Text(AppStrings.sentMessageTitle, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: MaskedText(text: appeal.maskedText),
                ),
              ),
            ),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(AppStrings.analystNoteTitle, style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Text(note, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: 8),
            Text(
              '${AppStrings.appealDateLabel}: '
              '${formatDateTime(appeal.createdAt)}',
              style: textTheme.bodySmall,
            ),
            if (resolvedAt != null)
              Text(
                '${AppStrings.appealResolvedLabel}: '
                '${formatDateTime(resolvedAt)}',
                style: textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
