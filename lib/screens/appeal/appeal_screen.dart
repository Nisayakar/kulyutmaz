import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/analysis_record.dart';
import '../../models/risk_level.dart';
import '../../providers/analysis_provider.dart';
import '../../providers/appeal_provider.dart';
import '../../services/report_draft.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/masked_text.dart';

class AppealScreen extends ConsumerStatefulWidget {
  const AppealScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AppealScreen> createState() => _AppealScreenState();
}

class _AppealScreenState extends ConsumerState<AppealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _send(AnalysisRecord record) async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    // Ekran gönderme sırasında kapanırsa `ref` kullanılamaz.
    final container = ProviderScope.containerOf(context, listen: false);
    final service = ref.read(appealServiceProvider);
    final reason = _reasonController.text;

    void refresh() => container
      ..invalidate(analysisRecordProvider(widget.id))
      ..invalidate(analysisHistoryProvider)
      ..invalidate(myAppealsProvider);

    void close() {
      // Kullanıcı bu sırada geri döndüyse alttaki ekran kapatılmamalı.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        context.pop();
      }
    }

    setState(() => _isSending = true);
    try {
      await service.submit(record, reason);
      refresh();
      showAppSnackBar(messenger, AppStrings.appealSent);
      close();
    } on AlreadyAppealedException catch (error) {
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
      appBar: AppBar(title: const Text(AppStrings.appealTitle)),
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
      return const EmptyView(
        message: AppStrings.resultNotFound,
        icon: Icons.search_off,
      );
    }
    // Gönderim sonrası ekran kapanırken içerik değişmesin.
    if (!_isSending) {
      if (record.appealedAt != null) {
        return const EmptyView(
          message: AppStrings.alreadyAppealed,
          icon: Icons.feedback_outlined,
        );
      }
      if (record.reportedAt != null) {
        return const EmptyView(
          message: AppStrings.appealOnReportedMessage,
          icon: Icons.flag,
        );
      }
      if (record.result.level == RiskLevel.low) {
        return const EmptyView(
          message: AppStrings.appealLowRisk,
          icon: Icons.info_outline,
        );
      }
    }
    return _content(record);
  }

  Widget _content(AnalysisRecord record) {
    final theme = Theme.of(context);
    final draft = buildReportDraft(record);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appealIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.appealMessageTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: MaskedText(text: draft.maskedText),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              enabled: !_isSending,
              minLines: 3,
              maxLines: 6,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: AppStrings.appealReasonLabel,
                hintText: AppStrings.appealReasonHint,
                helperText: AppStrings.appealReasonHelper,
                helperMaxLines: 2,
                alignLabelWithHint: true,
              ),
              validator: Validators.appealReason,
            ),
            const SizedBox(height: 24),
            LoadingButton(
              label: AppStrings.appealSubmit,
              isLoading: _isSending,
              onPressed: () => _send(record),
            ),
          ],
        ),
      ),
    );
  }
}
