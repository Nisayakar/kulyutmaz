import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/feed_campaign.dart';
import '../../models/risk_level.dart';
import '../../widgets/quote_box.dart';
import '../../widgets/score_badge.dart';
import '../../widgets/status_chip.dart';
import 'feed_messages.dart';

class FeedCampaignCard extends StatelessWidget {
  const FeedCampaignCard({
    super.key,
    required this.campaign,
    required this.onTap,
  });

  final FeedCampaign campaign;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final categoryName = campaign.categoryName;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ScoreBadge(score: campaign.score, level: campaign.level),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign.brandName ?? AppStrings.feedUnknownBrand,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (categoryName != null)
                          Text(categoryName, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(
                    label: feedVerifiedByLabel(campaign.verifiedBy),
                    tone: RiskLevel.high,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              QuoteBox(
                child: Text(
                  campaign.sampleText ?? AppStrings.feedNoSample,
                  style: textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  _meta(
                    context,
                    Icons.link,
                    campaign.primaryDomain ?? AppStrings.feedNoLink,
                  ),
                  _meta(
                    context,
                    Icons.flag_outlined,
                    '${campaign.uniqueReporterCount} '
                    '${AppStrings.feedReportersSuffix}',
                  ),
                  _meta(
                    context,
                    Icons.schedule,
                    formatDateTime(campaign.lastSeenAt),
                    semanticsLabel:
                        '${AppStrings.feedLastSeen}: '
                        '${formatDateTime(campaign.lastSeenAt)}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _meta(
    BuildContext context,
    IconData icon,
    String text, {
    String? semanticsLabel,
  }) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            semanticsLabel: semanticsLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
