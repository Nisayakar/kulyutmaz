import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/points_formatter.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/campaign_detail.dart';
import '../../models/risk_level.dart';
import '../../providers/analyst_provider.dart';
import '../../widgets/campaign_status_chip.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/masked_text.dart';
import '../../widgets/score_badge.dart';
import '../../widgets/section_title.dart';
import 'decision_dialog.dart';

class CampaignReviewScreen extends ConsumerStatefulWidget {
  const CampaignReviewScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<CampaignReviewScreen> createState() =>
      _CampaignReviewScreenState();
}

class _CampaignReviewScreenState extends ConsumerState<CampaignReviewScreen> {
  bool _isSending = false;

  Future<void> _decide(bool scam) async {
    final input = await showDecisionDialog(
      context,
      title: scam ? AppStrings.scamDialogTitle : AppStrings.safeDialogTitle,
      message: scam
          ? AppStrings.scamDialogMessage
          : AppStrings.safeDialogMessage,
      confirmLabel: AppStrings.confirm,
    );
    if (input == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    // Ekran işlem sırasında kapanırsa `ref` kullanılamaz.
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(analystRepositoryProvider);

    setState(() => _isSending = true);
    try {
      await repository.reviewCampaign(
        widget.id,
        scam ? 'scam' : 'safe',
        input.note,
      );
      invalidateAnalystData(container);
      showAppSnackBar(messenger, AppStrings.decisionSaved);
      // Kullanıcı bu sırada geri döndüyse alttaki ekran kapatılmamalı.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        context.pop();
      }
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.campaignReviewTitle)),
      body: SafeArea(
        child: ref
            .watch(campaignDetailProvider(widget.id))
            .when(
              // Karar sonrası ekran kapanırken yükleniyor göstergesi çıkmasın.
              skipLoadingOnReload: _isSending,
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: errorMessage(error),
                onRetry: () =>
                    ref.invalidate(campaignDetailProvider(widget.id)),
              ),
              data: (campaign) => campaign == null
                  ? const EmptyView(
                      message: AppStrings.campaignNotFound,
                      icon: Icons.search_off,
                    )
                  : _content(campaign),
            ),
      ),
    );
  }

  Widget _content(CampaignDetail campaign) {
    final textTheme = Theme.of(context).textTheme;
    final score = campaign.avgRiskScore.round();
    final verifiedBy = campaign.verifiedBy;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CampaignStatusChip(status: campaign.status),
                    const Spacer(),
                    ScoreBadge(score: score, level: RiskLevel.fromScore(score)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${AppStrings.averageRisk}: '
                  '${campaign.avgRiskScore.toStringAsFixed(1)}/100',
                  style: textTheme.bodyMedium,
                ),
                Text(
                  '${campaign.uniqueReporterCount} '
                  '${AppStrings.reporterCountShort} '
                  '(${campaign.reportCount} ${AppStrings.reportWord})',
                  style: textTheme.bodyMedium,
                ),
                Text(
                  '${AppStrings.domainLabel}: ${campaign.primaryDomain ?? '–'}',
                  style: textTheme.bodyMedium,
                ),
                if (campaign.brandName != null)
                  Text(
                    '${AppStrings.brandLabel}: ${campaign.brandName}',
                    style: textTheme.bodyMedium,
                  ),
                if (campaign.categoryName != null)
                  Text(
                    '${AppStrings.categoryLabel}: ${campaign.categoryName}',
                    style: textTheme.bodyMedium,
                  ),
                Text(
                  '${AppStrings.firstSeenLabel}: '
                  '${formatDateTime(campaign.firstSeenAt)} · '
                  '${AppStrings.lastSeenLabel}: '
                  '${formatDateTime(campaign.lastSeenAt)}',
                  style: textTheme.bodyMedium,
                ),
                if (verifiedBy != null)
                  Text(
                    '${AppStrings.decisionLabel}: '
                    '${verifiedBy == 'analyst' ? AppStrings.decisionAnalyst : AppStrings.decisionCommunity}',
                    style: textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
        ),
        const SectionTitle(AppStrings.sampleReportsTitle),
        for (final report in campaign.reports) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MaskedText(text: report.maskedText),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ScoreBadge(
                        score: report.riskScore,
                        level: report.riskLevel,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          [
                            for (final rule in report.rules)
                              '${rule.name} ${formatPoints(rule.points)}',
                          ].join(', '),
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (campaign.reviews.isNotEmpty) ...[
          const SectionTitle(AppStrings.pastDecisionsTitle),
          for (final review in campaign.reviews)
            ListTile(
              dense: true,
              title: Text(
                review.decision == 'scam'
                    ? AppStrings.decisionScam
                    : AppStrings.decisionSafe,
              ),
              subtitle: Text(
                [
                  if (review.note != null) review.note!,
                  formatDateTime(review.createdAt),
                ].join('\n'),
              ),
            ),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.gpp_bad_outlined),
                label: const Text(AppStrings.decisionScam),
                onPressed: _isSending ? null : () => _decide(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.verified_user_outlined),
                label: const Text(AppStrings.decisionSafe),
                onPressed: _isSending ? null : () => _decide(false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
