import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import 'kul_mascot.dart';

class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    super.key,
    this.mood = KulMood.calm,
    this.mascotSize = 120,
  });

  final KulMood mood;
  final double mascotSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KulMascot(mood: mood, size: mascotSize),
        const SizedBox(height: 16),
        Text(
          AppStrings.appName,
          style: textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.appSubtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
