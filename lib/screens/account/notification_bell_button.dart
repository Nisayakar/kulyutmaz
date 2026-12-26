import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/notification_provider.dart';
import '../../services/notification_format.dart';

/// Okunmamış bildirim sayısını gösteren zil düğmesi.
class NotificationBellButton extends ConsumerWidget {
  const NotificationBellButton({super.key, required this.basePath});

  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationCountProvider);
    final count = unread.hasError ? 0 : unread.value ?? 0;

    return IconButton(
      tooltip: AppStrings.notificationsTitle,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(unreadBadgeLabel(count)),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () async {
        await context.push('$basePath/notifications');
        if (context.mounted) ref.invalidate(unreadNotificationCountProvider);
      },
    );
  }
}
