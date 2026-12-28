import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../models/risk_level.dart';
import '../../providers/feed_provider.dart';
import '../../widgets/home_nav_tile.dart';
import 'feed_messages.dart';

class FeedHomeCard extends ConsumerWidget {
  const FeedHomeCard({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(recentVerifiedCountProvider).value;

    return HomeNavTile(
      icon: Icons.gpp_bad_outlined,
      title: AppStrings.feedTitle,
      subtitle: count == null
          ? AppStrings.feedHomeSubtitleDefault
          : recentVerifiedSubtitle(count),
      iconBackground: riskLevelContainerColor(context, RiskLevel.high),
      iconForeground: riskLevelColor(context, RiskLevel.high),
      onTap: () async {
        await context.push('$basePath/feed');
        if (context.mounted) ref.invalidate(recentVerifiedCountProvider);
      },
    );
  }
}
