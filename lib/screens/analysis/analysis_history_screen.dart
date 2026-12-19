import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/analysis_record.dart';
import '../../providers/analysis_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/score_badge.dart';

class AnalysisHistoryScreen extends ConsumerWidget {
  const AnalysisHistoryScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.clearHistory),
        content: const Text(AppStrings.clearHistoryBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.clear),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(analysisHistoryStoreProvider).clear();
      ref.invalidate(analysisHistoryProvider);
      showAppSnackBar(messenger, AppStrings.historyCleared);
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(analysisHistoryProvider);
    final hasRecords = history.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.historyTitle),
        actions: [
          if (hasRecords)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: AppStrings.clearHistory,
              onPressed: () => _confirmClear(context, ref),
            ),
        ],
      ),
      body: SafeArea(
        child: history.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(analysisHistoryProvider),
          ),
          data: (records) => records.isEmpty
              ? const EmptyView(
                  message: AppStrings.historyEmpty,
                  icon: Icons.history,
                )
              : _list(ref, records),
        ),
      ),
    );
  }

  Widget _list(WidgetRef ref, List<AnalysisRecord> records) {
    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(analysisHistoryProvider.future);
        } catch (_) {
          // Hata, ekranın hata durumunda gösterilir.
        }
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: records.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final record = records[index];
          final result = record.result;
          return Card(
            child: ListTile(
              leading: ScoreBadge(score: result.score, level: result.level),
              title: Text(
                record.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${result.level.label} · ${record.source.label} · '
                '${formatDateTime(record.analyzedAt)}',
              ),
              onTap: () => context.push('/home/result/${record.id}'),
            ),
          );
        },
      ),
    );
  }
}
