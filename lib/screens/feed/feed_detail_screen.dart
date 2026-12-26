import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/points_formatter.dart';
import '../../models/app_role.dart';
import '../../models/feed_campaign_detail.dart';
import '../../models/risk_level.dart';
import '../../providers/auth_provider.dart';
import '../../providers/feed_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/masked_text.dart';
import '../../widgets/message_bubble_card.dart';
import '../../widgets/score_badge.dart';
import '../../widgets/section_title.dart';
import '../../widgets/status_chip.dart';
import '../family/send_family_alert_sheet.dart';
import 'feed_messages.dart';

class FeedDetailScreen extends ConsumerWidget {
  const FeedDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(feedDetailProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.feedDetailTitle)),
      body: SafeArea(
        child: detail.when(
          // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
          skipLoadingOnRefresh: !detail.hasError,
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(feedDetailProvider(id)),
          ),
          data: (campaign) => campaign == null
              ? const EmptyView(message: AppStrings.feedDetailGone)
              : _content(context, ref, campaign),
        ),
      ),
    );
  }

  /// Koyu tonlu özet kartı.
  Widget _summary(BuildContext context, FeedCampaignDetail campaign) {
    final textTheme = Theme.of(context).textTheme;
    final softWhite = Colors.white.withValues(alpha: 0.85);
    final dateStyle = textTheme.bodySmall?.copyWith(color: softWhite);
    final categoryName = campaign.categoryName;
    final verifiedAt = campaign.verifiedAt;

    return HeroCard(
      tone: HeroTone.ink,
      trailingSpace: 110,
      trailing: const KulMascot(
        mood: KulMood.alert,
        size: 116,
        showHalo: false,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const StatusChip(
                label: AppStrings.feedVerifiedChip,
                tone: RiskLevel.high,
              ),
              ScoreBadge(score: campaign.score, level: campaign.level),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            campaign.brandName ?? AppStrings.feedUnknownBrand,
            style: textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          if (categoryName != null)
            Text(
              categoryName,
              style: textTheme.bodyMedium?.copyWith(color: softWhite),
            ),
          const SizedBox(height: 10),
          Text(
            feedVerificationText(
              campaign.verifiedBy,
              campaign.uniqueReporterCount,
            ),
            style: textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            '${campaign.uniqueReporterCount} '
            '${AppStrings.feedReportersSuffix} '
            '(${campaign.reportCount} ${AppStrings.feedReportCountOpen})',
            style: dateStyle,
          ),
          Text(
            '${AppStrings.feedFirstSeen}: '
            '${formatDateTime(campaign.firstSeenAt)}',
            style: dateStyle,
          ),
          Text(
            '${AppStrings.feedLastSeen}: '
            '${formatDateTime(campaign.lastSeenAt)}',
            style: dateStyle,
          ),
          if (verifiedAt != null)
            Text(
              '${AppStrings.feedVerifiedAt}: ${formatDateTime(verifiedAt)}',
              style: dateStyle,
            ),
        ],
      ),
    );
  }

  /// "Ne yapmalısın?" adımının numarası.
  Widget _stepNumber(BuildContext context, int number) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$number',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    FeedCampaignDetail campaign,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final highColor = riskLevelColor(context, RiskLevel.high);
    final lowColor = riskLevelColor(context, RiskLevel.low);
    final sampleText = campaign.sampleText;
    final primaryDomain = campaign.primaryDomain;
    final isUser = ref.watch(roleStateProvider).value?.role == AppRole.user;

    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(feedDetailProvider(id).future);
        } catch (_) {
          // Hata, ekranın hata durumunda gösterilir.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        children: [
          _summary(context, campaign),
          const SectionTitle(AppStrings.feedSampleTitle),
          MessageBubbleCard(
            child: sampleText == null
                ? Text(AppStrings.feedNoSample, style: textTheme.bodyMedium)
                : MaskedText(text: sampleText),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.feedMaskedNote,
            style: textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (primaryDomain != null) ...[
            const SectionTitle(AppStrings.feedFakeDomainTitle),
            Card(
              color: riskLevelContainerColor(context, RiskLevel.high),
              child: ListTile(
                leading: Icon(Icons.link_off, color: highColor),
                title: Text(primaryDomain),
                subtitle: const Text(AppStrings.feedFakeDomainSubtitle),
              ),
            ),
          ],
          if (campaign.officialDomains.isNotEmpty) ...[
            const SectionTitle(AppStrings.feedOfficialDomainsTitle),
            Card(
              child: Column(
                children: [
                  for (final domain in campaign.officialDomains)
                    ListTile(
                      leading: Icon(Icons.verified_outlined, color: lowColor),
                      title: Text(domain),
                    ),
                ],
              ),
            ),
          ],
          if (campaign.rules.isNotEmpty) ...[
            const SectionTitle(AppStrings.feedWhyTitle),
            Card(
              child: Column(
                children: [
                  for (final rule in campaign.rules)
                    ListTile(
                      title: Text(rule.name),
                      subtitle: Text(rule.description),
                      trailing: Text(
                        formatPoints(rule.points),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: rule.points < 0 ? lowColor : highColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SectionTitle(AppStrings.feedAdviceTitle),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (var i = 0; i < AppStrings.feedAdvice.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _stepNumber(context, i + 1),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppStrings.feedAdvice[i],
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.family_restroom),
                label: const Text(AppStrings.familyAlertButton),
                onPressed: () =>
                    showSendFamilyAlertSheet(context, campaignId: id),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
