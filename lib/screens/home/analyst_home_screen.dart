import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/analyst_provider.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/role_home_scaffold.dart';

class AnalystHomeScreen extends ConsumerWidget {
  const AnalystHomeScreen({super.key});

  Widget _card(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String? subtitle,
    required String route,
  }) {
    return Card(
      child: ListTile(
        leading: IconBadge(icon: icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(route),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingCampaignCountProvider);
    final appeals = ref.watch(openAppealCountProvider);
    final pendingCount = pending.hasError ? null : pending.value;
    final appealCount = appeals.hasError ? null : appeals.value;

    return RoleHomeScaffold(
      title: AppStrings.analystPanelTitle,
      children: [
        _card(
          context,
          icon: Icons.inbox_outlined,
          title: AppStrings.queueTitle,
          subtitle: pendingCount == null
              ? null
              : pendingCount == 0
              ? AppStrings.queueCountNone
              : '$pendingCount ${AppStrings.queueCountSuffix}',
          route: '/analyst/queue',
        ),
        _card(
          context,
          icon: Icons.feedback_outlined,
          title: AppStrings.appealQueueTitle,
          subtitle: appealCount == null
              ? null
              : appealCount == 0
              ? AppStrings.appealQueueCountNone
              : '$appealCount ${AppStrings.appealQueueCountSuffix}',
          route: '/analyst/appeals',
        ),
        _card(
          context,
          icon: Icons.verified_outlined,
          title: AppStrings.suggestionsTitle,
          subtitle: AppStrings.suggestionsSubtitle,
          route: '/analyst/suggestions',
        ),
      ],
    );
  }
}
