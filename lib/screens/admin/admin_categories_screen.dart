import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/admin_category.dart';
import '../../models/risk_level.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/status_chip.dart';
import 'admin_async_view.dart';
import 'admin_refresh_list.dart';
import 'category_dialog.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  Future<void> _openDialog(
    BuildContext context, [
    AdminCategory? category,
  ]) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => CategoryDialog(category: category),
    );
    if (saved == true) {
      showAppSnackBar(messenger, AppStrings.adminCategorySaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.adminCategoriesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.adminAddCategory),
        onPressed: () => _openDialog(context),
      ),
      body: SafeArea(
        child: AdminAsyncView<List<AdminCategory>>(
          provider: adminCategoriesProvider,
          builder: (categories, onRefresh) => AdminRefreshList(
            onRefresh: onRefresh,
            bottomSpace: 80,
            children: [
              Text(
                AppStrings.adminCategoriesNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              for (final category in categories) _card(context, category),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, AdminCategory category) {
    final description = category.description;

    return Card(
      child: ListTile(
        title: Text(category.name),
        subtitle: description == null
            ? null
            : Text(description, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: category.isActive
            ? const Icon(Icons.edit_outlined)
            : const StatusChip(
                label: AppStrings.adminDisabledChip,
                tone: RiskLevel.medium,
              ),
        onTap: () => _openDialog(context, category),
      ),
    );
  }
}
