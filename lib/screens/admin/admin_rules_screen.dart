import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/points_formatter.dart';
import '../../models/admin_rule.dart';
import '../../models/risk_level.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/status_chip.dart';
import 'admin_async_view.dart';
import 'admin_refresh_list.dart';

class AdminRulesScreen extends StatelessWidget {
  const AdminRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.adminRulesTitle)),
      body: SafeArea(
        child: AdminAsyncView<List<AdminRule>>(
          provider: adminRulesProvider,
          builder: (rules, onRefresh) => AdminRefreshList(
            onRefresh: onRefresh,
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(
                    AppStrings.adminRulesInfo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              for (final rule in rules) _card(context, rule),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, AdminRule rule) {
    final textTheme = Theme.of(context).textTheme;
    final pointsColor = rule.weight == 0
        ? null
        : riskLevelColor(
            context,
            rule.weight > 0 ? RiskLevel.high : RiskLevel.low,
          );

    return Card(
      child: ListTile(
        title: Text(rule.name),
        subtitle: Text(rule.code, style: textTheme.bodySmall),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!rule.isActive) ...[
              const StatusChip(
                label: AppStrings.adminDisabledChip,
                tone: RiskLevel.medium,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              formatPoints(rule.weight),
              style: textTheme.titleMedium?.copyWith(
                color: pointsColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        onTap: () => context.push('/admin/rule/${rule.id}'),
      ),
    );
  }
}
