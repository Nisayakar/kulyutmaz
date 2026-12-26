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
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/message_bubble_card.dart';
import '../../widgets/risk_level_chip.dart';
import '../../widgets/risk_score_ring.dart';
import '../../widgets/rule_hit_tile.dart';
import '../feed/feed_messages.dart';

class AnalysisResultScreen extends ConsumerWidget {
  const AnalysisResultScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(analysisRecordProvider(id));
    // Seviye bilinince üst çubuk özet bölümünün rengini alır.
    final level = value.value?.result.level;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.resultTitle),
        backgroundColor: level == null
            ? null
            : riskLevelContainerColor(context, level),
      ),
      body: SafeArea(
        child: value.when(
          skipLoadingOnRefresh: false,
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(analysisRecordProvider(id)),
          ),
          data: (record) => record == null
              ? const EmptyView(message: AppStrings.resultNotFound)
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
    final color = riskLevelColor(context, RiskLevel.high);
    return [
      const SizedBox(height: 12),
      Card(
        color: riskLevelContainerColor(context, RiskLevel.high),
        child: ListTile(
          leading: Icon(Icons.gpp_bad_outlined, color: color),
          title: Text(
            AppStrings.feedMatchTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: color),
          ),
          subtitle: Text(verifiedMatchSubtitle(match)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/home/feed/${match.id}'),
        ),
      ),
    ];
  }

  Widget _summary(BuildContext context, AnalysisRecord record) {
    final textTheme = Theme.of(context).textTheme;
    final result = record.result;
    final (verdict, mood) = switch (result.level) {
      RiskLevel.low => (AppStrings.verdictLow, KulMood.happy),
      RiskLevel.medium => (AppStrings.verdictMedium, KulMood.alert),
      RiskLevel.high => (AppStrings.verdictHigh, KulMood.alarm),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      decoration: BoxDecoration(
        color: riskLevelContainerColor(context, result.level),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Halkanın izi zeminle aynı renkte olduğu için içi kart rengidir.
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).cardTheme.color,
                ),
                child: RiskScoreRing(
                  score: result.score,
                  level: result.level,
                  size: 170,
                ),
              ),
              Transform.translate(
                offset: const Offset(-24, 34),
                child: KulMascot(mood: mood, size: 104, showHalo: false),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RiskLevelChip(level: result.level),
          const SizedBox(height: 10),
          Text(
            verdict,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            '${record.source.label} · ${formatDateTime(record.analyzedAt)}',
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, AnalysisRecord record) {
    final textTheme = Theme.of(context).textTheme;
    final sectionStyle = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
    );
    final result = record.result;
    final details = [
      ..._matchSection(context, ref, record),
      ..._reportSection(context, record),
      ..._appealSection(context, record),
      const SizedBox(height: 24),
      Text(AppStrings.whyTitle, style: sectionStyle),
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
        Text(AppStrings.linkHostsTitle, style: sectionStyle),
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
      Text(AppStrings.messageLabel, style: sectionStyle),
      const SizedBox(height: 8),
      MessageBubbleCard(child: SelectableText(record.text)),
      const SizedBox(height: 16),
      Text(
        '${AppStrings.ruleSetVersion}: ${result.ruleSetVersion}',
        style: textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _summary(context, record),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: details,
          ),
        ),
      ],
    );
  }
}
