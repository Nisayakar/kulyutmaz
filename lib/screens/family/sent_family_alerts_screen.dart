import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/risk_level.dart';
import '../../models/sent_family_alert.dart';
import '../../providers/family_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/quote_box.dart';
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
              ? const EmptyView(message: AppStrings.familySentEmpty)
              : AdminRefreshList(
                  onRefresh: onRefresh,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  spacing: 12,
                  children: [
                    for (final (index, alert) in alerts.indexed)
                      if (index < 6)
                        FadeSlideIn(
                          index: index,
                          child: _alertCard(context, alert),
                        )
                      else
                        _alertCard(context, alert),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _alertCard(BuildContext context, SentFamilyAlert alert) {
    final note = alert.note;

    final name = alert.recipientName ?? AppStrings.familyUnknownPerson;

    return Card(
      child: ListTile(
        leading: InitialsAvatar(name: name),
        title: Text(name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${alert.brandName ?? AppStrings.familyUnknownBrand} · '
              '${formatDateTime(alert.createdAt)}',
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              QuoteBox(
                child: Text(
                  '"$note"',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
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
