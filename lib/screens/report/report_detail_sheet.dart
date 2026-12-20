import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/points_formatter.dart';
import '../../models/my_report.dart';
import '../../models/risk_level.dart';
import '../../widgets/campaign_status_chip.dart';
import '../../widgets/masked_text.dart';
import '../../widgets/score_badge.dart';
import 'report_messages.dart';

class ReportDetailSheet extends StatelessWidget {
  const ReportDetailSheet({super.key, required this.report});

  final MyReport report;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CampaignStatusChip(status: report.status),
                const Spacer(),
                ScoreBadge(score: report.riskScore, level: report.riskLevel),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              campaignStatusExplanation(report.status, report.verifiedBy),
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(AppStrings.sentMessageTitle, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: MaskedText(text: report.maskedText),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(AppStrings.triggeredRulesTitle, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            if (report.rules.isEmpty)
              Text(AppStrings.noRuleInfo, style: textTheme.bodySmall)
            else
              for (final rule in report.rules)
                ListTile(
                  dense: true,
                  title: Text(rule.name),
                  trailing: Text(
                    formatPoints(rule.points),
                    style: textTheme.titleSmall?.copyWith(
                      color: riskLevelColor(
                        context,
                        rule.points < 0 ? RiskLevel.low : RiskLevel.high,
                      ),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            const SizedBox(height: 8),
            Text(
              '${AppStrings.reportDateLabel}: '
              '${formatDateTime(report.createdAt)}',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
