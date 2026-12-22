import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../models/staff_appeal.dart';
import '../../providers/analyst_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/score_badge.dart';

class AppealQueueScreen extends ConsumerWidget {
  const AppealQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appeals = ref.watch(openAppealsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appealQueueTitle)),
      body: SafeArea(
        child: appeals.when(
          // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
          skipLoadingOnRefresh: !appeals.hasError,
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(openAppealsProvider),
          ),
          data: (items) => items.isEmpty
              ? const EmptyView(
                  message: AppStrings.appealQueueEmpty,
                  icon: Icons.feedback_outlined,
                )
              : _list(ref, items),
        ),
      ),
    );
  }

  Widget _list(WidgetRef ref, List<StaffAppeal> appeals) {
    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(openAppealsProvider.future);
        } catch (_) {
          // Hata, ekranın hata durumunda gösterilir.
        }
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: appeals.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final appeal = appeals[index];
          return Card(
            child: ListTile(
              leading: ScoreBadge(
                score: appeal.riskScore,
                level: appeal.riskLevel,
              ),
              title: Text(
                appeal.maskedText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppStrings.appealReasonPrefix}: ${appeal.reason}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(formatDateTime(appeal.createdAt)),
                ],
              ),
              onTap: () => context.push('/analyst/appeal/${appeal.id}'),
            ),
          );
        },
      ),
    );
  }
}
