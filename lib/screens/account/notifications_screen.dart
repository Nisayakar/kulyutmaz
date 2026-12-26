import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/app_notification.dart';
import '../../models/app_notification_type.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/notification_format.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/icon_badge.dart';
import '../admin/admin_async_view.dart';
import '../admin/admin_refresh_list.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, required this.basePath});

  final String basePath;

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _busy = false;
  bool _markingAll = false;

  void _refreshNotifications(ProviderContainer container) => container
    ..invalidate(notificationsProvider)
    ..invalidate(unreadNotificationCountProvider);

  Future<void> _markAllRead() async {
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _markingAll = true);
    try {
      await ref.read(notificationRepositoryProvider).markAllRead();
      _refreshNotifications(container);
      showAppSnackBar(messenger, AppStrings.allNotificationsRead);
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
    }
    if (mounted) setState(() => _markingAll = false);
  }

  Future<void> _open(AppNotification notification) async {
    if (_busy) return;
    _busy = true;
    final container = ProviderScope.containerOf(context, listen: false);
    final role = ref.read(roleStateProvider).value?.role;
    if (!notification.isRead) {
      try {
        await ref
            .read(notificationRepositoryProvider)
            .markRead(notification.id);
      } catch (_) {
        // Okundu işaretlenemese de ilgili ekran açılır.
      }
      _refreshNotifications(container);
    }
    _busy = false;
    if (!mounted || role == null) return;
    final target = notificationTarget(notification.type, role);
    if (target != null) await context.push(target);
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(notificationsProvider).value ?? const [];
    final hasUnread = list.any((notification) => !notification.isRead);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.notificationsTitle),
        actions: [
          if (hasUnread)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: AppStrings.markAllRead,
              onPressed: _markingAll ? null : _markAllRead,
            ),
        ],
      ),
      body: SafeArea(
        child: AdminAsyncView<List<AppNotification>>(
          provider: notificationsProvider,
          builder: (notifications, onRefresh) => notifications.isEmpty
              ? const EmptyView(
                  message: AppStrings.notificationsEmpty,
                  icon: Icons.notifications_none,
                )
              : AdminRefreshList(
                  onRefresh: onRefresh,
                  children: [
                    for (final notification in notifications)
                      _notificationCard(notification),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _notificationCard(AppNotification notification) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: IconBadge(icon: _iconFor(notification.type)),
        title: Text(
          notification.title,
          style: notification.isRead
              ? null
              : const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notification.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              formatDateTime(notification.createdAt),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Icon(Icons.circle, size: 10, color: theme.colorScheme.primary),
        onTap: () => _open(notification),
      ),
    );
  }

  IconData _iconFor(AppNotificationType? type) => switch (type) {
    AppNotificationType.reportResult => Icons.flag_outlined,
    AppNotificationType.appealResult => Icons.feedback_outlined,
    AppNotificationType.familyAlert => Icons.family_restroom,
    AppNotificationType.roleChanged => Icons.manage_accounts_outlined,
    AppNotificationType.suggestionResult => Icons.verified_outlined,
    null => Icons.notifications_outlined,
  };
}
