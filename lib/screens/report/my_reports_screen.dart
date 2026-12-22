import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../models/my_report.dart';
import '../../providers/report_provider.dart';
import '../../widgets/campaign_status_chip.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/score_badge.dart';
import 'my_appeals_tab.dart';
import 'report_detail_sheet.dart';

class MyReportsScreen extends ConsumerWidget {
  const MyReportsScreen({super.key, this.initialTab = 0});

  /// 0: ihbarlar, 1: itirazlar.
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(myReportsProvider);

    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.myReportsTitle),
          bottom: const TabBar(
            tabs: [
              Tab(text: AppStrings.myReportsTab),
              Tab(text: AppStrings.myAppealsTab),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [_reportsTab(ref, reports), const MyAppealsTab()],
          ),
        ),
      ),
    );
  }

  Widget _reportsTab(WidgetRef ref, AsyncValue<List<MyReport>> reports) {
    return reports.when(
      // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
      skipLoadingOnRefresh: !reports.hasError,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(myReportsProvider),
      ),
      data: (items) => items.isEmpty
          ? const EmptyView(
              message: AppStrings.myReportsEmpty,
              icon: Icons.flag_outlined,
            )
          : _list(ref, items),
    );
  }

  Widget _list(WidgetRef ref, List<MyReport> reports) {
    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(myReportsProvider.future);
        } catch (_) {
          // Hata, ekranın hata durumunda gösterilir.
        }
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: reports.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final report = reports[index];
          return Card(
            child: ListTile(
              leading: ScoreBadge(
                score: report.riskScore,
                level: report.riskLevel,
              ),
              title: Text(
                report.maskedText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${report.uniqueReporterCount} '
                '${AppStrings.reporterCountSuffix} · '
                '${formatDateTime(report.createdAt)}',
              ),
              trailing: CampaignStatusChip(status: report.status),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => ReportDetailSheet(report: report),
              ),
            ),
          );
        },
      ),
    );
  }
}
