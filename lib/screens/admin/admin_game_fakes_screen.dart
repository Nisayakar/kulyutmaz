import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../models/game_fake_domain.dart';
import '../../models/risk_level.dart';
import '../../providers/admin_provider.dart';
import '../../providers/game_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/status_chip.dart';
import '../game/game_domain_text.dart';
import 'admin_async_view.dart';
import 'admin_refresh_list.dart';

class AdminGameFakesScreen extends ConsumerWidget {
  const AdminGameFakesScreen({super.key});

  Future<void> _open(BuildContext context, String id) async {
    final container = ProviderScope.containerOf(context, listen: false);
    await context.push('/admin/oyun/$id');
    container.invalidate(adminGameFakesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brandNames = <int, String>{
      for (final brand in ref.watch(adminBrandsProvider).value ?? const [])
        brand.id: brand.name,
    };

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.gameAdminTitle)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.gameAdminNew),
        onPressed: () => _open(context, 'new'),
      ),
      body: SafeArea(
        child: AdminAsyncView<List<GameFakeDomain>>(
          provider: adminGameFakesProvider,
          builder: (fakes, onRefresh) => fakes.isEmpty
              ? const EmptyView(message: AppStrings.gameAdminEmpty)
              : AdminRefreshList(
                  onRefresh: onRefresh,
                  padding: const EdgeInsets.all(20),
                  spacing: 12,
                  bottomSpace: 80,
                  children: [
                    _infoCard(context),
                    Card(
                      child: Column(
                        children: [
                          for (final (index, fake) in fakes.indexed) ...[
                            if (index > 0) const Divider(height: 1),
                            _row(context, fake, brandNames[fake.brandId]),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _infoCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          AppStrings.gameAdminInfo,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, GameFakeDomain fake, String? brandName) {
    final brand = brandName ?? AppStrings.gameAdminNoBrand;

    return ListTile(
      leading: const IconBadge(icon: Icons.public),
      title: GameDomainText(
        domain: fake.domain,
        trick: fake.trick,
        trickBackground: riskLevelContainerColor(context, RiskLevel.high),
        trickForeground: riskLevelColor(context, RiskLevel.high),
        style: Theme.of(
          context,
        ).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '$brand · ${fake.reason.split('\n').first}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: fake.isActive
          ? const Icon(Icons.chevron_right)
          : const StatusChip(
              label: AppStrings.gameAdminInactive,
              tone: RiskLevel.medium,
            ),
      onTap: () => _open(context, '${fake.id}'),
    );
  }
}
