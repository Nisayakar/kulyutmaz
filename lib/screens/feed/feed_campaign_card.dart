import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/feed_campaign.dart';
import '../../models/risk_level.dart';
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
    final mutedColor = theme.colorScheme.onSurfaceVariant;
    final categoryName = campaign.categoryName;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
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
                          style: textTheme.titleMedium,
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
              Text(
                campaign.sampleText ?? AppStrings.feedNoSample,
                style: textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.link, size: 16, color: mutedColor),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      campaign.primaryDomain ?? AppStrings.feedNoLink,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${campaign.uniqueReporterCount} '
                '${AppStrings.feedReportersSuffix} · '
                '${AppStrings.feedLastSeenPrefix}: '
                '${formatDateTime(campaign.lastSeenAt)}',
                style: textTheme.bodySmall?.copyWith(color: mutedColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
