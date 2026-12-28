import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../widgets/home_nav_tile.dart';

class MyReportsHomeTile extends StatelessWidget {
  const MyReportsHomeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return HomeNavTile(
      icon: Icons.flag_outlined,
      title: AppStrings.myReportsTitle,
      subtitle: AppStrings.myReportsSubtitleWithAppeals,
      iconBackground: colorScheme.primaryContainer,
      iconForeground: colorScheme.primary,
      onTap: () => context.push('/home/reports'),
    );
  }
}
