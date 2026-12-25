import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/icon_badge.dart';

class FamilyAlertsHomeCard extends ConsumerWidget {
  const FamilyAlertsHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadFamilyAlertCountProvider);
    final count = unread.hasError ? null : unread.value;

    return Card(
      child: ListTile(
        leading: const IconBadge(icon: Icons.notifications_active_outlined),
        title: const Text(AppStrings.familyAlertsCardTitle),
        subtitle: count == null ? null : Text(familyAlertsSubtitle(count)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await context.push('/family/alerts');
          if (context.mounted) ref.invalidate(unreadFamilyAlertCountProvider);
        },
      ),
    );
  }
}
