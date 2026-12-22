import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/feed_provider.dart';
import '../../widgets/icon_badge.dart';
import 'feed_messages.dart';

class FeedHomeCard extends ConsumerWidget {
  const FeedHomeCard({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(recentVerifiedCountProvider).value;

    return Card(
      child: ListTile(
        leading: const IconBadge(icon: Icons.gpp_bad_outlined),
        title: const Text(AppStrings.feedTitle),
        subtitle: Text(
          count == null
              ? AppStrings.feedHomeSubtitleDefault
              : recentVerifiedSubtitle(count),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await context.push('$basePath/feed');
          if (context.mounted) ref.invalidate(recentVerifiedCountProvider);
        },
      ),
    );
  }
}
