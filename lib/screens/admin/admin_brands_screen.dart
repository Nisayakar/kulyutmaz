import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../models/admin_brand.dart';
import '../../models/risk_level.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/status_chip.dart';
import 'admin_async_view.dart';
import 'admin_refresh_list.dart';

class AdminBrandsScreen extends StatelessWidget {
  const AdminBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.adminBrandsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.adminAddBrand),
        onPressed: () => context.push('/admin/brand/new'),
      ),
      body: SafeArea(
        child: AdminAsyncView<List<AdminBrand>>(
          provider: adminBrandsProvider,
          builder: (brands, onRefresh) => brands.isEmpty
              ? const EmptyView(
                  message: AppStrings.adminBrandsEmpty,
                  icon: Icons.business_outlined,
                )
              : AdminRefreshList(
                  onRefresh: onRefresh,
                  bottomSpace: 80,
                  children: [for (final brand in brands) _card(context, brand)],
                ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, AdminBrand brand) {
    return Card(
      child: ListTile(
        title: Text(brand.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${brand.categoryName ?? AppStrings.adminNoCategory} · '
              '${brand.domains.length} '
              '${AppStrings.adminOfficialDomainCountSuffix}',
            ),
            Text(
              '${AppStrings.adminKeywordsPrefix}: ${brand.keywords.join(', ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: brand.isActive
            ? const Icon(Icons.chevron_right)
            : const StatusChip(
                label: AppStrings.adminDisabledChip,
                tone: RiskLevel.medium,
              ),
        onTap: () => context.push('/admin/brand/${brand.id}'),
      ),
    );
  }
}
