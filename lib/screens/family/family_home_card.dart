import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../models/risk_level.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/home_nav_tile.dart';

class FamilyHomeCard extends ConsumerWidget {
  const FamilyHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(familyMembersProvider);
    final count = members.hasError ? 0 : members.value?.length ?? 0;

    return HomeNavTile(
      icon: Icons.family_restroom,
      title: AppStrings.familyTitle,
      subtitle: familyHomeSubtitle(count),
      iconBackground: riskLevelContainerColor(context, RiskLevel.low),
      iconForeground: riskLevelColor(context, RiskLevel.low),
      onTap: () async {
        await context.push('/home/family');
        if (context.mounted) ref.invalidate(familyMembersProvider);
      },
    );
  }
}
