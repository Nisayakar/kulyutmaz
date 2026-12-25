import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/risk_level.dart';
import '../../models/sent_family_alert.dart';
import '../../providers/family_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/status_chip.dart';
import '../admin/admin_async_view.dart';
import '../admin/admin_refresh_list.dart';

class SentFamilyAlertsScreen extends StatelessWidget {
  const SentFamilyAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.familySentTitle)),
      body: SafeArea(
        child: AdminAsyncView<List<SentFamilyAlert>>(
          provider: sentFamilyAlertsProvider,
          builder: (alerts, onRefresh) => alerts.isEmpty
              ? const EmptyView(
                  message: AppStrings.familySentEmpty,
                  icon: Icons.send_outlined,
                )
              : AdminRefreshList(
                  onRefresh: onRefresh,
                  children: [
                    for (final alert in alerts) _alertCard(context, alert),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _alertCard(BuildContext context, SentFamilyAlert alert) {
    final note = alert.note;

    return Card(
      child: ListTile(
        title: Text(alert.recipientName ?? AppStrings.familyUnknownPerson),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${alert.brandName ?? AppStrings.familyUnknownBrand} · '
              '${formatDateTime(alert.createdAt)}',
            ),
            if (note != null)
              Text('"$note"', maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: alert.isRead
            ? const StatusChip(
                label: AppStrings.familyAlertReadChip,
                tone: RiskLevel.low,
              )
            : const StatusChip(
                label: AppStrings.familyAlertUnreadChip,
                tone: RiskLevel.medium,
              ),
        onTap: () => context.push('/home/feed/${alert.campaignId}'),
      ),
    );
  }
}
