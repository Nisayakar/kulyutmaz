import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/appeal_status.dart';
import '../../models/staff_appeal.dart';
import '../../providers/analyst_provider.dart';
import '../../widgets/appeal_status_chip.dart';
import '../../widgets/campaign_status_chip.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/masked_text.dart';
import '../../widgets/score_badge.dart';
import '../../widgets/section_title.dart';
import 'decision_dialog.dart';

class AppealReviewScreen extends ConsumerStatefulWidget {
  const AppealReviewScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AppealReviewScreen> createState() => _AppealReviewScreenState();
}

class _AppealReviewScreenState extends ConsumerState<AppealReviewScreen> {
  bool _isSending = false;

  Future<void> _decide(StaffAppeal appeal, {required bool accept}) async {
    final input = await showDecisionDialog(
      context,
      title: accept
          ? AppStrings.acceptDialogTitle
          : AppStrings.rejectDialogTitle,
      message: accept
          ? AppStrings.acceptDialogMessage
          : AppStrings.rejectDialogMessage,
      confirmLabel: accept ? AppStrings.accept : AppStrings.reject,
      suggestedDomain: accept ? appeal.suggestedDomain : null,
    );
    if (input == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    // Ekran işlem sırasında kapanırsa `ref` kullanılamaz.
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(analystRepositoryProvider);

    setState(() => _isSending = true);
    try {
      final suggested = await repository.resolveAppeal(
        widget.id,
        accept: accept,
        note: input.note,
        suggestDomain: input.suggestDomain,
      );
      invalidateAnalystData(container);
      showAppSnackBar(
        messenger,
        suggested
            ? AppStrings.appealResolvedWithSuggestion
            : AppStrings.appealResolved,
      );
      // Kullanıcı bu sırada geri döndüyse alttaki ekran kapatılmamalı.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        context.pop();
      }
    } catch (error) {
      // Başka bir analist sonuçlandırmışsa ekran güncel durumu göstersin.
      if (error is AppException &&
          error.message == AppStrings.alreadyResolved) {
        invalidateAnalystData(container);
      }
      showAppSnackBar(messenger, errorMessage(error));
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appealReviewTitle)),
      body: SafeArea(
        child: ref
            .watch(staffAppealProvider(widget.id))
            .when(
              // Karar sonrası ekran kapanırken yükleniyor göstergesi çıkmasın.
              skipLoadingOnReload: _isSending,
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: errorMessage(error),
                onRetry: () => ref.invalidate(staffAppealProvider(widget.id)),
              ),
              data: (appeal) => appeal == null
                  ? const EmptyView(
                      message: AppStrings.appealNotFound,
                      icon: Icons.search_off,
                    )
                  : _content(appeal),
            ),
      ),
    );
  }

  Widget _content(StaffAppeal appeal) {
    final textTheme = Theme.of(context).textTheme;
    final note = appeal.resolutionNote;
    final campaignStatus = appeal.campaignStatus;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            AppealStatusChip(status: appeal.status),
            const Spacer(),
            ScoreBadge(score: appeal.riskScore, level: appeal.riskLevel),
          ],
        ),
        const SectionTitle(AppStrings.appealReasonTitle),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: Text(appeal.reason, style: textTheme.bodyMedium),
            ),
          ),
        ),
        const SectionTitle(AppStrings.messageTitle),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: MaskedText(text: appeal.maskedText),
            ),
          ),
        ),
        const SectionTitle(AppStrings.linkedCampaignTitle),
        if (appeal.campaignId != null && campaignStatus != null)
          Card(
            child: ListTile(
              title: Text(appeal.campaignDomain ?? AppStrings.noDomain),
              subtitle: appeal.campaignBrandName == null
                  ? null
                  : Text(appeal.campaignBrandName!),
              trailing: CampaignStatusChip(status: campaignStatus),
              onTap: () =>
                  context.push('/analyst/campaign/${appeal.campaignId}'),
            ),
          )
        else
          Text(AppStrings.noLinkedCampaign, style: textTheme.bodyMedium),
        if (appeal.status == AppealStatus.open) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text(AppStrings.accept),
                  onPressed: _isSending
                      ? null
                      : () => _decide(appeal, accept: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.close),
                  label: const Text(AppStrings.reject),
                  onPressed: _isSending
                      ? null
                      : () => _decide(appeal, accept: false),
                ),
              ),
            ],
          ),
        ] else if (note != null && note.isNotEmpty) ...[
          const SectionTitle(AppStrings.analystNoteTitle),
          Text(note, style: textTheme.bodyMedium),
        ],
      ],
    );
  }
}
