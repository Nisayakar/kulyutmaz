import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/icon_badge.dart';

class FamilyLinksCard extends ConsumerWidget {
  const FamilyLinksCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(familyMembersProvider);
    final people = links.hasError ? null : links.value;

    return Card(
      child: ListTile(
        leading: const IconBadge(icon: Icons.family_restroom),
        title: const Text(AppStrings.familyLinksCardTitle),
        subtitle: people == null
            ? null
            : Text(
                familyLinksSubtitle(people),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await context.push('/family/join');
          if (context.mounted) ref.invalidate(familyMembersProvider);
        },
      ),
    );
  }
}
