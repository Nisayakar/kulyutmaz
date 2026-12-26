import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../models/risk_level.dart';
import '../../providers/analyst_provider.dart';
import '../../widgets/home_nav_tile.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/role_home_scaffold.dart';

class AnalystHomeScreen extends ConsumerWidget {
  const AnalystHomeScreen({super.key});

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String? subtitle,
    required String route,
    required RiskLevel tone,
  }) {
    return HomeNavTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      iconBackground: riskLevelContainerColor(context, tone),
      iconForeground: riskLevelColor(context, tone),
      onTap: () => context.push(route),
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
        HomeNavGrid(
          tiles: [
            _tile(
              context,
              icon: Icons.inbox_outlined,
              title: AppStrings.queueTitle,
              subtitle: pendingCount == null
                  ? null
                  : pendingCount == 0
                  ? AppStrings.queueCountNone
                  : '$pendingCount ${AppStrings.queueCountSuffix}',
              route: '/analyst/queue',
              tone: RiskLevel.high,
            ),
            _tile(
              context,
              icon: Icons.feedback_outlined,
              title: AppStrings.appealQueueTitle,
              subtitle: appealCount == null
                  ? null
                  : appealCount == 0
                  ? AppStrings.appealQueueCountNone
                  : '$appealCount ${AppStrings.appealQueueCountSuffix}',
              route: '/analyst/appeals',
              tone: RiskLevel.medium,
            ),
          ],
        ),
        Card(
          child: ListTile(
            leading: const IconBadge(icon: Icons.verified_outlined),
            title: const Text(AppStrings.suggestionsTitle),
            subtitle: const Text(AppStrings.suggestionsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/analyst/suggestions'),
          ),
        ),
      ],
    );
  }
}
