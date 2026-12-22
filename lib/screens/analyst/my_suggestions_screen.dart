import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../models/domain_suggestion.dart';
import '../../providers/analyst_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/suggestion_status_chip.dart';

class MySuggestionsScreen extends ConsumerWidget {
  const MySuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions = ref.watch(mySuggestionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.suggestionsTitle)),
      body: SafeArea(
        child: suggestions.when(
          // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
          skipLoadingOnRefresh: !suggestions.hasError,
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(mySuggestionsProvider),
          ),
          data: (items) => items.isEmpty
              ? const EmptyView(
                  message: AppStrings.suggestionsEmpty,
                  icon: Icons.verified_outlined,
                )
              : _list(ref, items),
        ),
      ),
    );
  }

  Widget _list(WidgetRef ref, List<DomainSuggestion> suggestions) {
    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(mySuggestionsProvider.future);
        } catch (_) {
          // Hata, ekranın hata durumunda gösterilir.
        }
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return Card(
            child: ListTile(
              leading: const IconBadge(icon: Icons.language),
              title: Text(suggestion.domain),
              subtitle: Text(
                '${suggestion.brandName ?? AppStrings.noBrand} · '
                '${formatDateTime(suggestion.createdAt)}',
              ),
              trailing: SuggestionStatusChip(status: suggestion.status),
            ),
          );
        },
      ),
    );
  }
}
