import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../models/admin_user.dart';
import '../../models/admin_user_filter.dart';
import '../../models/app_role.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/icon_badge.dart';
import 'admin_async_view.dart';
import 'admin_refresh_list.dart';
import 'admin_user_status_chip.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  static const _searchDelay = Duration(milliseconds: 400);
  static const _userLimit = 50;

  final _searchController = TextEditingController();
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuery(String text) {
    _searchTimer?.cancel();
    ref.read(adminUserFilterProvider.notifier).setQuery(text);
  }

  void _onSearchChanged(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () => _applyQuery(text));
    setState(() {});
  }

  void _clearSearch() {
    _searchController.clear();
    _applyQuery('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminUserFilterProvider);
    final roles = <(String?, String)>[
      (null, AppStrings.adminAllFilter),
      for (final role in [
        AppRole.user,
        AppRole.analyst,
        AppRole.admin,
        AppRole.familyViewer,
      ])
        (role.code, role.label),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.adminUsersTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                controller: _searchController,
                maxLength: 100,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                onSubmitted: _applyQuery,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: AppStrings.adminUserSearchHint,
                  counterText: '',
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: AppStrings.adminClearSearch,
                          onPressed: _clearSearch,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 8,
                children: [
                  for (final (code, label) in roles)
                    ChoiceChip(
                      label: Text(label),
                      selected: filter.roleCode == code,
                      onSelected: (_) => ref
                          .read(adminUserFilterProvider.notifier)
                          .setRole(code),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AdminAsyncView<List<AdminUser>>(
                provider: adminUsersProvider,
                builder: (users, onRefresh) =>
                    _results(users, filter, onRefresh),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _results(
    List<AdminUser> users,
    AdminUserFilter filter,
    Future<void> Function() onRefresh,
  ) {
    if (users.isEmpty) {
      return filter == const AdminUserFilter()
          ? const EmptyView(
              message: AppStrings.adminUsersEmpty,
              icon: Icons.people_outline,
            )
          : const EmptyView(
              message: AppStrings.adminUsersEmptyFiltered,
              icon: Icons.search_off,
            );
    }

    return AdminRefreshList(
      onRefresh: onRefresh,
      children: [
        for (final user in users)
          Card(
            child: ListTile(
              leading: const IconBadge(icon: Icons.person_outline),
              title: Text(user.fullName),
              subtitle: Text(
                '${user.email}\n${user.cityName ?? AppStrings.adminNoCity}',
              ),
              trailing: AdminUserStatusChip(
                role: user.role,
                isActive: user.isActive,
              ),
              onTap: () => context.push('/admin/user/${user.id}'),
            ),
          ),
        if (users.length >= _userLimit)
          Text(
            AppStrings.adminUserLimitNote,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
