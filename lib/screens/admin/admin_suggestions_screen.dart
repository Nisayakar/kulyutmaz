import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/admin_suggestion.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/suggestion_status_chip.dart';
import 'admin_async_view.dart';
import 'admin_confirm_dialog.dart';
import 'admin_refresh_list.dart';
import 'admin_write.dart';
import 'approve_suggestion_dialog.dart';

class AdminSuggestionsScreen extends ConsumerStatefulWidget {
  const AdminSuggestionsScreen({super.key});

  @override
  ConsumerState<AdminSuggestionsScreen> createState() =>
      _AdminSuggestionsScreenState();
}

class _AdminSuggestionsScreenState
    extends ConsumerState<AdminSuggestionsScreen> {
  String? _busyId;

  Future<void> _approve(AdminSuggestion suggestion) async {
    final brandId = await showDialog<int>(
      context: context,
      builder: (_) => ApproveSuggestionDialog(suggestion: suggestion),
    );
    if (brandId == null || !mounted) return;
    await _review(suggestion.id, approve: true, brandId: brandId);
  }

  Future<void> _reject(AdminSuggestion suggestion) async {
    final confirmed = await showAdminConfirmDialog(
      context,
      title: AppStrings.adminRejectTitle,
      message: AppStrings.adminRejectMessage(suggestion.domain),
      confirmLabel: AppStrings.adminReject,
    );
    if (!confirmed || !mounted) return;
    await _review(suggestion.id, approve: false);
  }

  Future<void> _review(String id, {required bool approve, int? brandId}) async {
    final repository = ref.read(adminRepositoryProvider);
    setState(() => _busyId = id);
    await runAdminWrite(
      context,
      action: () =>
          repository.reviewSuggestion(id, approve: approve, brandId: brandId),
      successMessage: approve
          ? AppStrings.adminSuggestionApproved
          : AppStrings.adminSuggestionRejected,
    );
    if (mounted) setState(() => _busyId = null);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.adminSuggestionsTitle),
          bottom: const TabBar(
            tabs: [
              Tab(text: AppStrings.adminPendingTab),
              Tab(text: AppStrings.adminResolvedTab),
            ],
          ),
        ),
        body: SafeArea(child: TabBarView(children: [_tab(true), _tab(false)])),
      ),
    );
  }

  Widget _tab(bool pending) => AdminAsyncView<List<AdminSuggestion>>(
    provider: adminSuggestionsProvider(pending),
    builder: (suggestions, onRefresh) => suggestions.isEmpty
        ? EmptyView(
            message: pending
                ? AppStrings.adminPendingEmpty
                : AppStrings.adminResolvedEmpty,
            icon: Icons.inbox_outlined,
          )
        : AdminRefreshList(
            onRefresh: onRefresh,
            children: [
              for (final suggestion in suggestions) _card(suggestion, pending),
            ],
          ),
  );

  Widget _card(AdminSuggestion suggestion, bool pending) {
    final textTheme = Theme.of(context).textTheme;
    final reviewedAt = suggestion.reviewedAt;
    // Aynı anda tek karar gönderilir.
    final isBusy = _busyId != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.language),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(suggestion.domain, style: textTheme.titleMedium),
                ),
                if (!pending) ...[
                  const SizedBox(width: 8),
                  SuggestionStatusChip(status: suggestion.status),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${AppStrings.adminSuggesterLabel}: '
              '${suggestion.suggestedByName ?? AppStrings.adminUnknownSuggester}'
              ' · ${formatDateTime(suggestion.createdAt)}',
              style: textTheme.bodySmall,
            ),
            Text(
              '${AppStrings.brandLabel}: '
              '${suggestion.brandName ?? AppStrings.noBrand}',
              style: textTheme.bodySmall,
            ),
            if (!pending && reviewedAt != null)
              Text(
                '${AppStrings.adminDecisionDateLabel}: '
                '${formatDateTime(reviewedAt)}',
                style: textTheme.bodySmall,
              ),
            if (pending) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: isBusy ? null : () => _reject(suggestion),
                    child: const Text(AppStrings.adminReject),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: isBusy ? null : () => _approve(suggestion),
                    child: const Text(AppStrings.adminApprove),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
