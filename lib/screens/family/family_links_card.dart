import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../models/risk_level.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/home_nav_tile.dart';

class FamilyLinksCard extends ConsumerWidget {
  const FamilyLinksCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(familyMembersProvider);
    final people = links.hasError ? null : links.value;

    return HomeNavTile(
      icon: Icons.family_restroom,
      title: AppStrings.familyLinksCardTitle,
      subtitle: people == null ? null : familyLinksSubtitle(people),
      iconBackground: riskLevelContainerColor(context, RiskLevel.low),
      iconForeground: riskLevelColor(context, RiskLevel.low),
      onTap: () async {
        await context.push('/family/join');
        if (context.mounted) ref.invalidate(familyMembersProvider);
      },
    );
  }
}
