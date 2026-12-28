import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/analysis_record.dart';
import '../../providers/analysis_provider.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/score_badge.dart';

/// Ana sayfadaki en yeni üç analiz.
class RecentAnalysesSection extends ConsumerWidget {
  const RecentAnalysesSection({super.key});

  static const _visibleCount = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(analysisHistoryProvider);
    final records = history.hasError ? null : history.value;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.recentChecksTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (records != null)
                    Text(
                      records.isEmpty
                          ? AppStrings.historyEmptySubtitle
                          : '${records.length} '
                                '${AppStrings.historyCountSuffix}',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => context.push('/home/history'),
              child: const Text(AppStrings.seeAll),
            ),
          ],
        ),
        const SizedBox(height: 8),
        history.when(
          loading: () => _skeleton(context),
          error: (_, _) => const SizedBox.shrink(),
          data: (items) => items.isEmpty
              ? _emptyHint(context)
              : _card(context, items.take(_visibleCount).toList()),
        ),
      ],
    );
  }

  Widget _emptyHint(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: () => context.push('/home/analyze'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const IconBadge(icon: Icons.manage_search_rounded, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppStrings.recentChecksEmpty,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _skeleton(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;

    return Column(
      children: [
        for (var i = 0; i < _visibleCount; i++)
          Container(
            height: 64,
            margin: EdgeInsets.only(top: i == 0 ? 0 : 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
      ],
    );
  }

  Widget _card(BuildContext context, List<AnalysisRecord> records) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Column(
        children: [
          for (final (index, record) in records.indexed) ...[
            if (index > 0) const Divider(height: 1),
            ListTile(
              leading: IconBadge(
                icon: Icons.sms_outlined,
                size: 40,
                background: colorScheme.surfaceContainerHigh,
                foreground: colorScheme.onSurfaceVariant,
              ),
              title: Text(
                record.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${record.source.label} · '
                '${formatDateTime(record.analyzedAt)}',
              ),
              trailing: ScoreBadge(
                score: record.result.score,
                level: record.result.level,
              ),
              onTap: () => context.push('/home/result/${record.id}'),
            ),
          ],
        ],
      ),
    );
  }
}
