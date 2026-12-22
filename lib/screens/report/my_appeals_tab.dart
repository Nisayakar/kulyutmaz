import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../models/my_appeal.dart';
import '../../providers/appeal_provider.dart';
import '../../widgets/appeal_status_chip.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/score_badge.dart';
import 'appeal_detail_sheet.dart';

class MyAppealsTab extends ConsumerWidget {
  const MyAppealsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appeals = ref.watch(myAppealsProvider);

    return appeals.when(
      // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
      skipLoadingOnRefresh: !appeals.hasError,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(myAppealsProvider),
      ),
      data: (items) => items.isEmpty
          ? const EmptyView(
              message: AppStrings.myAppealsEmpty,
              icon: Icons.feedback_outlined,
            )
          : _list(ref, items),
    );
  }

  Widget _list(WidgetRef ref, List<MyAppeal> appeals) {
    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(myAppealsProvider.future);
        } catch (_) {
          // Hata, sekmenin hata durumunda gösterilir.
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
              subtitle: Text(formatDateTime(appeal.createdAt)),
              trailing: AppealStatusChip(status: appeal.status),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => AppealDetailSheet(appeal: appeal),
              ),
            ),
          );
        },
      ),
    );
  }
}
