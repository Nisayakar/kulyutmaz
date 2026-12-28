import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../models/audit_entry.dart';
import '../../providers/admin_provider.dart';
import '../../services/audit_format.dart';
import '../../widgets/empty_view.dart';
import 'admin_async_view.dart';
import 'admin_refresh_list.dart';
import 'audit_detail_sheet.dart';

const _auditTables = [
  'user_roles',
  'detection_rules',
  'brands',
  'brand_domains',
  'categories',
  'trusted_domain_suggestions',
];

class AdminAuditScreen extends ConsumerWidget {
  const AdminAuditScreen({super.key});

  static const _entryLimit = 100;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(adminAuditTableProvider);
    final roleNames = ref.watch(adminRoleNamesProvider).value ?? const {};
    final brandNames = <int, String>{
      for (final brand in ref.watch(adminBrandsProvider).value ?? const [])
        brand.id: brand.name,
    };
    final categoryNames = <int, String>{
      for (final category
          in ref.watch(adminCategoriesProvider).value ?? const [])
        category.id: category.name,
    };

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.adminAuditTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 8,
                children: [
                  for (final table in [null, ..._auditTables])
                    ChoiceChip(
                      label: Text(
                        table == null
                            ? AppStrings.adminAllFilter
                            : auditTableLabel(table),
                      ),
                      selected: selected == table,
                      onSelected: (_) => ref
                          .read(adminAuditTableProvider.notifier)
                          .setTable(table),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AdminAsyncView<List<AuditEntry>>(
                provider: adminAuditLogsProvider,
                builder: (entries, onRefresh) => entries.isEmpty
                    ? const EmptyView(message: AppStrings.auditEmpty)
                    : AdminRefreshList(
                        onRefresh: onRefresh,
                        children: [
                          for (final entry in entries)
                            _card(
                              context,
                              entry,
                              roleNames,
                              brandNames,
                              categoryNames,
                            ),
                          if (entries.length >= _entryLimit)
                            Text(
                              AppStrings.auditLimitNote,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    AuditEntry entry,
    Map<int, String> roleNames,
    Map<int, String> brandNames,
    Map<int, String> categoryNames,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(switch (entry.action) {
          'insert' => Icons.add_circle_outline,
          'delete' => Icons.delete_outline,
          _ => Icons.edit_outlined,
        }),
        title: Text(AuditDetailSheet.titleOf(entry)),
        subtitle: Text(AuditDetailSheet.subtitleOf(entry)),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => AuditDetailSheet(
            entry: entry,
            roleNames: roleNames,
            brandNames: brandNames,
            categoryNames: categoryNames,
          ),
        ),
      ),
    );
  }
}
