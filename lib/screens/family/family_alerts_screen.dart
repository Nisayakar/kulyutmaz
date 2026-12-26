import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/received_family_alert.dart';
import '../../models/risk_level.dart';
import '../../providers/family_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/pulse_dot.dart';
import '../../widgets/quote_box.dart';
import '../admin/admin_async_view.dart';
import '../admin/admin_refresh_list.dart';

class FamilyAlertsScreen extends ConsumerStatefulWidget {
  const FamilyAlertsScreen({super.key});

  @override
  ConsumerState<FamilyAlertsScreen> createState() => _FamilyAlertsScreenState();
}

class _FamilyAlertsScreenState extends ConsumerState<FamilyAlertsScreen> {
  bool _busy = false;

  Future<void> _open(ReceivedFamilyAlert alert) async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    if (!alert.isRead) {
      try {
        await ref.read(familyRepositoryProvider).markAlertRead(alert.id);
      } catch (_) {
        // Okundu işaretlenemese de kampanya ayrıntısı açılır.
      }
      container
        ..invalidate(receivedFamilyAlertsProvider)
        ..invalidate(unreadFamilyAlertCountProvider);
    }
    _busy = false;
    if (!mounted) return;
    if (alert.campaignVerified) {
      await context.push('/family/feed/${alert.campaignId}');
    } else {
      showAppSnackBar(messenger, AppStrings.familyCampaignGone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.familyReceivedTitle)),
      body: SafeArea(
        // Yakınlar çoğunlukla yaşça büyüktür; yazılar en az %15 büyük çizilir.
        child: MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.15,
          child: AdminAsyncView<List<ReceivedFamilyAlert>>(
            provider: receivedFamilyAlertsProvider,
            builder: (alerts, onRefresh) => alerts.isEmpty
                ? const EmptyView(message: AppStrings.familyReceivedEmpty)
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
                          FadeSlideIn(index: index, child: _alertCard(alert))
                        else
                          _alertCard(alert),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _alertCard(ReceivedFamilyAlert alert) {
    final theme = Theme.of(context);
    final categoryName = alert.categoryName;
    final brandName = alert.brandName ?? AppStrings.familyUnknownBrand;
    final note = alert.note;

    final highColor = riskLevelColor(context, RiskLevel.high);

    return Card(
      shape: alert.isRead
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: highColor, width: 2),
            ),
      child: ListTile(
        leading: IconBadge(
          icon: Icons.gpp_bad_outlined,
          background: alert.isRead
              ? null
              : riskLevelContainerColor(context, RiskLevel.high),
          foreground: alert.isRead ? null : highColor,
        ),
        title: Text(
          AppStrings.familyAlertHeadline(
            alert.senderName ?? AppStrings.familyDefaultSender,
          ),
          style: alert.isRead
              ? null
              : const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              categoryName == null ? brandName : '$brandName · $categoryName',
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              QuoteBox(
                child: Text(
                  '"$note"',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              formatDateTime(alert.createdAt),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        trailing: alert.isRead ? null : PulseDot(color: highColor),
        onTap: () => _open(alert),
      ),
    );
  }
}
