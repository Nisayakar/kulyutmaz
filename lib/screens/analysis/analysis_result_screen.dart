import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../models/analysis_record.dart';
import '../../models/risk_level.dart';
import '../../providers/analysis_provider.dart';
import '../../providers/feed_provider.dart';
import '../../services/feed_params.dart';
import '../../services/report_draft.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/risk_level_chip.dart';
import '../../widgets/rule_hit_tile.dart';
import '../feed/feed_messages.dart';

class AnalysisResultScreen extends ConsumerWidget {
  const AnalysisResultScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.resultTitle)),
      body: SafeArea(
        child: ref
            .watch(analysisRecordProvider(id))
            .when(
              skipLoadingOnRefresh: false,
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: errorMessage(error),
                onRetry: () => ref.invalidate(analysisRecordProvider(id)),
              ),
              data: (record) => record == null
                  ? const EmptyView(
                      message: AppStrings.resultNotFound,
                      icon: Icons.search_off,
                    )
                  : _content(context, ref, record),
            ),
      ),
    );
  }

  List<Widget> _reportSection(BuildContext context, AnalysisRecord record) {
    final theme = Theme.of(context);
    final reportedAt = record.reportedAt;

    if (canReport(record)) {
      return [
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.flag_outlined),
            label: const Text(AppStrings.reportButton),
            onPressed: () => context.push('/home/report/${record.id}'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.reportButtonHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ];
    }
    if (reportedAt == null) return const [];
    return [
      const SizedBox(height: 16),
      Card(
        child: ListTile(
          leading: Icon(
            Icons.check_circle_outline,
            color: riskLevelColor(context, RiskLevel.low),
          ),
          title: const Text(AppStrings.reportedTitle),
          subtitle: Text(formatDateTime(reportedAt)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/home/reports'),
        ),
      ),
    ];
  }

  List<Widget> _appealSection(BuildContext context, AnalysisRecord record) {
    final appealedAt = record.appealedAt;

    if (canAppeal(record)) {
      return [
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.feedback_outlined),
            label: const Text(AppStrings.appealButton),
            onPressed: () => context.push('/home/appeal/${record.id}'),
          ),
        ),
      ];
    }
    if (appealedAt == null) return const [];
    return [
      const SizedBox(height: 16),
      Card(
        child: ListTile(
          leading: Icon(
            Icons.feedback_outlined,
            color: riskLevelColor(context, RiskLevel.medium),
          ),
          title: const Text(AppStrings.appealedTitle),
          subtitle: Text(formatDateTime(appealedAt)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/home/reports?tab=appeals'),
        ),
      ),
    ];
  }

  List<Widget> _matchSection(
    BuildContext context,
    WidgetRef ref,
    AnalysisRecord record,
  ) {
    final match = ref
        .watch(verifiedMatchProvider(recordFingerprint(record)))
        .value;
    if (match == null) return const [];
    return [
      const SizedBox(height: 16),
      Card(
        child: ListTile(
          leading: Icon(
            Icons.gpp_bad_outlined,
            color: riskLevelColor(context, RiskLevel.high),
          ),
          title: Text(
            AppStrings.feedMatchTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(verifiedMatchSubtitle(match)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/home/feed/${match.id}'),
        ),
      ),
    ];
  }

  Widget _content(BuildContext context, WidgetRef ref, AnalysisRecord record) {
    final textTheme = Theme.of(context).textTheme;
    final result = record.result;
    final verdict = switch (result.level) {
      RiskLevel.low => AppStrings.verdictLow,
      RiskLevel.medium => AppStrings.verdictMedium,
      RiskLevel.high => AppStrings.verdictHigh,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                RiskLevelChip(level: result.level),
                const SizedBox(height: 12),
                Text(
                  '${result.score}/100',
                  style: textTheme.headlineLarge?.copyWith(
                    color: riskLevelColor(context, result.level),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  verdict,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  '${record.source.label} · '
                  '${formatDateTime(record.analyzedAt)}',
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        ..._matchSection(context, ref, record),
        ..._reportSection(context, record),
        ..._appealSection(context, record),
        const SizedBox(height: 24),
        Text(AppStrings.whyTitle, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        if (result.hits.isEmpty)
          Card(
            child: ListTile(
              leading: Icon(
                Icons.check_circle_outline,
                color: riskLevelColor(context, RiskLevel.low),
              ),
              title: const Text(AppStrings.noRuleHits),
            ),
          )
        else
          for (final hit in result.hits) ...[
            RuleHitTile(hit: hit),
            const SizedBox(height: 8),
          ],
        if (result.linkHosts.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(AppStrings.linkHostsTitle, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final host in result.linkHosts) Chip(label: Text(host)),
            ],
          ),
        ],
        const SizedBox(height: 24),
        Text(AppStrings.messageLabel, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(record.text),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${AppStrings.ruleSetVersion}: ${result.ruleSetVersion}',
          style: textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
