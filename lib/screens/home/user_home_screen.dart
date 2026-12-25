import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../models/analysis_source.dart';
import '../../providers/analysis_provider.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/role_home_scaffold.dart';
import '../../widgets/sms_protection_card.dart';
import '../analysis/analysis_actions.dart';
import '../family/family_home_card.dart';
import '../feed/feed_home_card.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  final _subscriptions = <ProviderSubscription<String?>>[];

  @override
  void initState() {
    super.initState();
    // `ref.listen`, ekranın üstünde başka ekran varken duraklatılır; paylaşım
    // ve bildirim dokunuşu o sırada da karşılanmalıdır.
    final container = ProviderScope.containerOf(context, listen: false);
    for (final provider in [
      pendingSharedTextProvider,
      pendingResultIdProvider,
    ]) {
      _subscriptions.add(
        container.listen(provider, (_, value) {
          if (value != null) scheduleMicrotask(_handlePending);
        }),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _handlePending());
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }

  Future<void> _handlePending() async {
    if (!mounted) return;
    final text = ref.read(pendingSharedTextProvider.notifier).take();
    if (text != null) {
      await runAnalysisAndOpenResult(
        context,
        ref,
        text: text,
        source: AnalysisSource.share,
      );
    }
    if (!mounted) return;
    final id = ref.read(pendingResultIdProvider.notifier).take();
    if (id != null) unawaited(context.push('/home/result/$id'));
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(analysisHistoryProvider);
    final records = history.hasError ? null : history.value;

    return RoleHomeScaffold(
      title: AppStrings.appName,
      children: [
        Card(
          child: ListTile(
            leading: const IconBadge(icon: Icons.manage_search),
            title: const Text(AppStrings.analyzeCardTitle),
            subtitle: const Text(AppStrings.analyzeCardSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/home/analyze'),
          ),
        ),
        const SmsProtectionCard(),
        Card(
          child: ListTile(
            leading: const IconBadge(icon: Icons.history),
            title: const Text(AppStrings.historyTitle),
            subtitle: records == null
                ? null
                : Text(
                    records.isEmpty
                        ? AppStrings.historyEmptySubtitle
                        : '${records.length} ${AppStrings.historyCountSuffix}',
                  ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/home/history'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const IconBadge(icon: Icons.flag_outlined),
            title: const Text(AppStrings.myReportsTitle),
            subtitle: const Text(AppStrings.myReportsSubtitleWithAppeals),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/home/reports'),
          ),
        ),
        const FeedHomeCard(basePath: '/home'),
        const FamilyHomeCard(),
      ],
    );
  }
}
