import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/error_message.dart';
import '../core/utils/snack_bar_helper.dart';
import '../providers/auth_provider.dart';
import '../screens/account/notification_bell_button.dart';
import 'error_view.dart';
import 'hero_card.dart';
import 'icon_badge.dart';
import 'loading_view.dart';

class RoleHomeScaffold extends ConsumerWidget {
  const RoleHomeScaffold({
    super.key,
    required this.title,
    this.children = const [],
  });

  final String title;

  /// Karşılama kartının altında gösterilen role özel kartlar.
  final List<Widget> children;

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Çıkış yap'),
        content: const Text('Hesabından çıkmak istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await ref.read(authControllerProvider.notifier).signOut();
    if (!ok) {
      showAppSnackBar(
        messenger,
        errorMessage(ref.read(authControllerProvider).error),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final role = ref.watch(roleStateProvider).value?.role;
    final textTheme = Theme.of(context).textTheme;
    final detailColor = Colors.white.withValues(alpha: 0.9);
    final detailStyle = TextStyle(color: detailColor);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (role != null) ...[
            NotificationBellButton(basePath: role.homePath),
            IconButton(
              icon: const Icon(Icons.account_circle_outlined),
              tooltip: AppStrings.profileTitle,
              onPressed: () => context.push('${role.homePath}/profile'),
            ),
          ],
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış yap',
            onPressed: () => _confirmSignOut(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: profile.when(
            skipLoadingOnRefresh: false,
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(
              message: errorMessage(error),
              onRetry: () => ref.invalidate(currentProfileProvider),
            ),
            data: (data) {
              if (data == null) return const LoadingView();
              final cityName = data.cityName;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HeroCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Merhaba, ${data.fullName}',
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (role != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  color: detailColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(role.label, style: detailStyle),
                                ),
                              ],
                            ),
                          ],
                          if (cityName != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  color: detailColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(cityName, style: detailStyle),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    for (final child in children) ...[
                      const SizedBox(height: 16),
                      child,
                    ],
                    const SizedBox(height: 16),
                    Card(
                      child: ListTile(
                        leading: const IconBadge(
                          icon: Icons.fact_check_outlined,
                        ),
                        title: const Text(AppStrings.howItWorksTitle),
                        subtitle: const Text(AppStrings.howItWorksSubtitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/how-it-works'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
