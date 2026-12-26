import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/icon_badge.dart';

class FamilyHomeCard extends ConsumerWidget {
  const FamilyHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(familyMembersProvider);
    final count = members.hasError ? 0 : members.value?.length ?? 0;

    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: ListTile(
        leading: IconBadge(
          icon: Icons.family_restroom,
          background: theme.cardTheme.color,
        ),
        title: const Text(AppStrings.familyTitle),
        subtitle: Text(familyHomeSubtitle(count)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await context.push('/home/family');
          if (context.mounted) ref.invalidate(familyMembersProvider);
        },
      ),
    );
  }
}
