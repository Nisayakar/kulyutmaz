import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/personal_data_masker.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/analysis_record.dart';
import '../../models/risk_level.dart';
import '../../providers/analysis_provider.dart';
import '../../providers/report_provider.dart';
import '../../services/report_draft.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/masked_text.dart';
import '../../widgets/message_bubble_card.dart';
import '../../widgets/score_badge.dart';
import 'report_messages.dart';

class ReportPreviewScreen extends ConsumerStatefulWidget {
  const ReportPreviewScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ReportPreviewScreen> createState() =>
      _ReportPreviewScreenState();
}

class _ReportPreviewScreenState extends ConsumerState<ReportPreviewScreen> {
  bool _isSending = false;

  Future<void> _send(AnalysisRecord record) async {
    final messenger = ScaffoldMessenger.of(context);
    // Ekran gönderme sırasında kapanırsa `ref` kullanılamaz.
    final container = ProviderScope.containerOf(context, listen: false);
    final service = ref.read(reportServiceProvider);

    void refresh() => container
      ..invalidate(analysisRecordProvider(widget.id))
      ..invalidate(analysisHistoryProvider)
      ..invalidate(myReportsProvider);

    void close() {
      // Kullanıcı bu sırada geri döndüyse alttaki ekran kapatılmamalı.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        context.pop();
      }
    }

    setState(() => _isSending = true);
    try {
      final outcome = await service.submit(record);
      refresh();
      showAppSnackBar(messenger, reportOutcomeMessage(outcome));
      close();
    } on AlreadyReportedException catch (error) {
      refresh();
      showAppSnackBar(messenger, errorMessage(error));
      close();
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.reportPreviewTitle)),
      body: SafeArea(
        child: ref
            .watch(analysisRecordProvider(widget.id))
            .when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: errorMessage(error),
                onRetry: () =>
                    ref.invalidate(analysisRecordProvider(widget.id)),
              ),
              data: _body,
            ),
      ),
    );
  }

  Widget _body(AnalysisRecord? record) {
    if (record == null) {
      return const EmptyView(message: AppStrings.resultNotFound);
    }
    // Gönderim sonrası ekran kapanırken içerik değişmesin.
    if (record.reportedAt != null && !_isSending) {
      return const EmptyView(message: AppStrings.alreadyReported);
    }
    if (record.result.level == RiskLevel.low) {
      return const EmptyView(message: AppStrings.lowRiskNotReportable);
    }
    return _content(record);
  }

  Widget _content(AnalysisRecord record) {
    final textTheme = Theme.of(context).textTheme;
    final draft = buildReportDraft(record);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(AppStrings.reportMessageTitle, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        MessageBubbleCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: MaskedText(text: draft.maskedText)),
              const SizedBox(width: 12),
              ScoreBadge(
                score: record.result.score,
                level: record.result.level,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (draft.maskedCount > 0) ...[
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: riskLevelColor(context, RiskLevel.low),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${draft.maskedCount} ${AppStrings.maskedCountSuffix}',
                  style: textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in MaskType.values)
                if (draft.maskCounts[type] case final count?)
                  Chip(label: Text('${type.label} · $count')),
            ],
          ),
        ] else
          Row(
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.nothingMasked,
                  style: textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        const SizedBox(height: 24),
        Text(AppStrings.whatIsSentTitle, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        const Card(
          child: Column(
            children: [
              ListTile(
                dense: true,
                leading: Icon(Icons.check),
                title: Text(AppStrings.sentInfo),
              ),
              ListTile(
                dense: true,
                leading: Icon(Icons.block),
                title: Text(AppStrings.notSentInfo),
              ),
              ListTile(
                dense: true,
                leading: Icon(Icons.groups_outlined),
                title: Text(AppStrings.communityInfo),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const KulBubble(
          mood: KulMood.alert,
          mascotSize: 64,
          text: AppStrings.reportBubble,
        ),
        const SizedBox(height: 16),
        LoadingButton(
          label: AppStrings.send,
          isLoading: _isSending,
          onPressed: () => _send(record),
        ),
      ],
    );
  }
}
