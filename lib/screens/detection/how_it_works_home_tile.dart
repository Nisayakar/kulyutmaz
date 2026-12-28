import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../widgets/home_nav_tile.dart';

class HowItWorksHomeTile extends StatelessWidget {
  const HowItWorksHomeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return HomeNavTile(
      icon: Icons.fact_check_outlined,
      title: AppStrings.howItWorksTitle,
      subtitle: AppStrings.howItWorksSubtitle,
      iconBackground: colorScheme.surfaceContainerHigh,
      iconForeground: colorScheme.onSurface,
      onTap: () => context.push('/how-it-works'),
    );
  }
}
