import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../models/queue_campaign.dart';
import '../../models/risk_level.dart';
import '../../providers/analyst_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/score_badge.dart';

class CampaignQueueScreen extends ConsumerWidget {
  const CampaignQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(campaignQueueProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.queueTitle)),
      body: SafeArea(
        child: queue.when(
          // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
          skipLoadingOnRefresh: !queue.hasError,
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(campaignQueueProvider),
          ),
          data: (items) => items.isEmpty
              ? const EmptyView(
                  message: AppStrings.queueEmpty,
                  icon: Icons.inbox_outlined,
                )
              : _list(ref, items),
        ),
      ),
    );
  }

  Widget _list(WidgetRef ref, List<QueueCampaign> campaigns) {
    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(campaignQueueProvider.future);
        } catch (_) {
          // Hata, ekranın hata durumunda gösterilir.
        }
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: campaigns.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final campaign = campaigns[index];
          final score = campaign.avgRiskScore.round();
          return Card(
            child: ListTile(
              leading: ScoreBadge(
                score: score,
                level: RiskLevel.fromScore(score),
              ),
              title: Text(
                campaign.sampleText ?? AppStrings.queueNoSample,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${campaign.uniqueReporterCount} '
                '${AppStrings.reporterCountShort} · '
                '${campaign.primaryDomain ?? AppStrings.queueNoLink}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/analyst/campaign/${campaign.id}'),
            ),
          );
        },
      ),
    );
  }
}
