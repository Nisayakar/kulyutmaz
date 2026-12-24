import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/admin_user_detail.dart';
import '../../models/app_role.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/section_title.dart';
import 'admin_async_view.dart';
import 'admin_confirm_dialog.dart';
import 'admin_user_status_chip.dart';
import 'admin_write.dart';

class AdminUserDetailScreen extends ConsumerStatefulWidget {
  const AdminUserDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AdminUserDetailScreen> createState() =>
      _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends ConsumerState<AdminUserDetailScreen> {
  bool _saving = false;

  Future<void> _write(
    Future<Object?> Function() action,
    String successMessage,
  ) async {
    setState(() => _saving = true);
    await runAdminWrite(
      context,
      action: action,
      successMessage: successMessage,
    );
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _changeRole(AdminUserDetail user, AppRole role) async {
    if (role == user.role) return;
    final confirmed = await showAdminConfirmDialog(
      context,
      title: AppStrings.adminChangeRoleTitle,
      message: AppStrings.adminChangeRoleMessage(user.fullName, role.label),
      confirmLabel: AppStrings.adminChangeRoleConfirm,
    );
    if (!confirmed || !mounted) return;
    final repository = ref.read(adminRepositoryProvider);
    await _write(
      () => repository.setUserRole(user.id, role),
      AppStrings.adminRoleUpdated,
    );
  }

  Future<void> _changeActive(AdminUserDetail user, bool active) async {
    final confirmed = await showAdminConfirmDialog(
      context,
      title: active
          ? AppStrings.adminActivateTitle
          : AppStrings.adminSuspendTitle,
      message: active
          ? AppStrings.adminActivateMessage
          : AppStrings.adminSuspendMessage,
      confirmLabel: active
          ? AppStrings.adminActivateConfirm
          : AppStrings.adminSuspendConfirm,
    );
    if (!confirmed || !mounted) return;
    final repository = ref.read(adminRepositoryProvider);
    await _write(
      () => repository.setUserActive(user.id, active),
      AppStrings.adminStatusUpdated,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.adminUserDetailTitle)),
      body: SafeArea(
        child: AdminAsyncView<AdminUserDetail?>(
          provider: adminUserProvider(widget.id),
          builder: (user, onRefresh) => user == null
              ? const EmptyView(
                  message: AppStrings.adminUserNotFound,
                  icon: Icons.search_off,
                )
              : RefreshIndicator(onRefresh: onRefresh, child: _content(user)),
        ),
      ),
    );
  }

  Widget _content(AdminUserDetail user) {
    final isSelf =
        ref.watch(authRepositoryProvider).currentUser?.id == widget.id;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _summary(user),
        const SectionTitle(AppStrings.adminRoleSection),
        if (isSelf)
          _note(AppStrings.adminSelfNote)
        else ...[
          if (user.role == AppRole.familyViewer)
            _note(AppStrings.adminFamilyRoleLocked)
          else
            _roleSelector(user),
          const SectionTitle(AppStrings.adminStatusSection),
          Card(
            child: SwitchListTile(
              title: const Text(AppStrings.adminAccountActive),
              subtitle: Text(
                user.isActive
                    ? AppStrings.adminAccountActiveHint
                    : AppStrings.adminAccountSuspendedHint,
              ),
              value: user.isActive,
              onChanged: _saving ? null : (value) => _changeActive(user, value),
            ),
          ),
        ],
      ],
    );
  }

  Widget _summary(AdminUserDetail user) {
    final textTheme = Theme.of(context).textTheme;
    final assignedBy = user.assignedByName;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.fullName, style: textTheme.titleLarge),
                      Text(user.email, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AdminUserStatusChip(role: user.role, isActive: user.isActive),
              ],
            ),
            const SizedBox(height: 8),
            for (final line in [
              '${AppStrings.adminCityLabel}: '
                  '${user.cityName ?? AppStrings.adminNoCity}',
              '${AppStrings.adminRegisteredLabel}: '
                  '${formatDateTime(user.createdAt)}',
              '${AppStrings.adminRoleAssignedLabel}: '
                  '${formatDateTime(user.assignedAt)}'
                  '${assignedBy == null ? '' : ' · $assignedBy'}',
              '${user.reportCount} ${AppStrings.adminReportCountSuffix} · '
                  '${user.appealCount} ${AppStrings.adminAppealCountSuffix}',
            ])
              Text(line, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _note(String text) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    ),
  );

  Widget _roleSelector(AdminUserDetail user) {
    final role = user.role;

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<AppRole>(
        segments: [
          for (final option in [AppRole.user, AppRole.analyst, AppRole.admin])
            ButtonSegment(value: option, label: Text(option.label)),
        ],
        selected: {?role},
        emptySelectionAllowed: role == null,
        showSelectedIcon: false,
        onSelectionChanged: _saving
            ? null
            : (selection) => _changeRole(user, selection.first),
      ),
    );
  }
}
