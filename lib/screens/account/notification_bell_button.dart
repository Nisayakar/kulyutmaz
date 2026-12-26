import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/notification_provider.dart';
import '../../services/notification_format.dart';
import '../../widgets/round_icon_button.dart';

/// Okunmamış bildirim sayısını gösteren zil düğmesi.
class NotificationBellButton extends ConsumerWidget {
  const NotificationBellButton({super.key, required this.basePath});

  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationCountProvider);
    final count = unread.hasError ? 0 : unread.value ?? 0;

    final colorScheme = Theme.of(context).colorScheme;

    return RoundIconButton(
      icon: Icons.notifications_outlined,
      tooltip: AppStrings.notificationsTitle,
      badge: count > 0
          ? Container(
              height: 18,
              constraints: const BoxConstraints(minWidth: 18),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  unreadBadgeLabel(count),
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            )
          : null,
      onPressed: () async {
        await context.push('$basePath/notifications');
        if (context.mounted) ref.invalidate(unreadNotificationCountProvider);
      },
    );
  }
}
