import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/family_invite.dart';
import '../../models/family_person.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/error_view.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_title.dart';
import '../admin/admin_confirm_dialog.dart';

const _maxMembers = 5;

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  bool _busy = false;

  /// Yazmayı çalıştırır, aile verilerini yeniletir ve sonucu bildirir.
  Future<void> _write<T>(
    Future<T> Function() action,
    String Function(T result) successMessage,
  ) async {
    // Ekran işlem sırasında kapanabilir; ikisi de await öncesinde alınır.
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _busy = true);
    try {
      final result = await action();
      invalidateFamilyData(container);
      showAppSnackBar(messenger, successMessage(result));
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeMember(FamilyPerson person) async {
    final confirmed = await showAdminConfirmDialog(
      context,
      title: AppStrings.familyRemoveTitle,
      message: AppStrings.familyRemoveMessage(person.fullName),
      confirmLabel: AppStrings.familyRemoveConfirm,
    );
    if (!confirmed || !mounted) return;
    final repository = ref.read(familyRepositoryProvider);
    await _write(
      () => repository.removeMember(person.linkId),
      (_) => AppStrings.familyMemberRemoved,
    );
  }

  Future<void> _shareInvite(FamilyInvite invite) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(shareServiceProvider).shareText(inviteShareText(invite));
    } catch (_) {
      showAppSnackBar(messenger, AppStrings.genericError);
    }
  }

  Future<void> _copyInvite(FamilyInvite invite) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: invite.code));
    showAppSnackBar(messenger, AppStrings.familyCodeCopied(invite.code));
  }

  Future<void> _deleteInvite(FamilyInvite invite) async {
    final confirmed = await showAdminConfirmDialog(
      context,
      title: AppStrings.familyDeleteInviteTitle,
      message: AppStrings.familyDeleteInviteMessage(invite.code),
      confirmLabel: AppStrings.familyDeleteInviteConfirm,
    );
    if (!confirmed || !mounted) return;
    final repository = ref.read(familyRepositoryProvider);
    await _write(
      () => repository.deleteInvite(invite.id),
      (_) => AppStrings.familyInviteDeleted,
    );
  }

  Future<void> _createInvite() => _write(
    ref.read(familyRepositoryProvider).createInvite,
    (invite) => AppStrings.familyInviteCreated(invite.code),
  );

  Future<void> _refresh() async {
    try {
      await Future.wait<Object?>([
        ref.refresh(familyMembersProvider.future),
        ref.refresh(familyInvitesProvider.future),
      ]);
    } catch (_) {
      // Hata, ekranın hata durumunda gösterilir.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.familyTitle)),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    final members = ref.watch(familyMembersProvider);
    final invites = ref.watch(familyInvitesProvider);
    final values = <AsyncValue<Object?>>[members, invites];

    // İlk yükleme ve "Tekrar dene" sonrası yükleniyor göstergesi görünür.
    if (values.any(
      (value) => value.isLoading && (!value.hasValue || value.hasError),
    )) {
      return const LoadingView();
    }
    for (final value in values) {
      if (value.hasError) {
        return ErrorView(
          message: errorMessage(value.error),
          onRetry: () => ref
            ..invalidate(familyMembersProvider)
            ..invalidate(familyInvitesProvider),
        );
      }
    }
    return _content(members.requireValue, invites.requireValue);
  }

  Widget _content(List<FamilyPerson> members, List<FamilyInvite> invites) {
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(AppStrings.familyInfo, style: textTheme.bodyMedium),
            ),
          ),
          SectionTitle(AppStrings.familyMembersSection(members.length)),
          _membersCard(members),
          const SectionTitle(AppStrings.familyInvitesSection),
          _invitesCard(invites, isFull: members.length >= _maxMembers),
          const SizedBox(height: 16),
          _navCard(
            icon: Icons.send_outlined,
            title: AppStrings.familySentTitle,
            subtitle: AppStrings.familySentSubtitle,
            path: '/home/family/sent',
          ),
          const SizedBox(height: 8),
          _navCard(
            icon: Icons.key_outlined,
            title: AppStrings.familyJoinCardTitle,
            subtitle: AppStrings.familyJoinCardSubtitle,
            path: '/home/join-family',
          ),
        ],
      ),
    );
  }

  Widget _membersCard(List<FamilyPerson> members) {
    return Card(
      child: Column(
        children: [
          if (members.isEmpty)
            const ListTile(title: Text(AppStrings.familyNoMember)),
          for (final person in members)
            ListTile(
              leading: const IconBadge(icon: Icons.person_outline),
              title: Text(person.fullName),
              subtitle: Text(
                '${AppStrings.familyMemberAdded}: '
                '${formatDateTime(person.linkedAt)}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.person_remove_outlined),
                tooltip: AppStrings.familyRemoveTooltip,
                onPressed: _busy ? null : () => _removeMember(person),
              ),
            ),
        ],
      ),
    );
  }

  Widget _invitesCard(List<FamilyInvite> invites, {required bool isFull}) {
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();

    return Card(
      child: Column(
        children: [
          if (invites.isEmpty)
            const ListTile(title: Text(AppStrings.familyNoInvite)),
          for (final invite in invites)
            ListTile(
              title: Text(
                invite.code,
                style: textTheme.titleMedium?.copyWith(letterSpacing: 2),
              ),
              subtitle: Text(inviteExpiryText(invite, now)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!invite.isExpiredAt(now)) ...[
                    IconButton(
                      icon: const Icon(Icons.share_outlined),
                      tooltip: AppStrings.familyShareTooltip,
                      onPressed: () => _shareInvite(invite),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy),
                      tooltip: AppStrings.familyCopyTooltip,
                      onPressed: () => _copyInvite(invite),
                    ),
                  ],
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: AppStrings.familyDeleteTooltip,
                    onPressed: _busy ? null : () => _deleteInvite(invite),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: isFull
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const FilledButton(
                        onPressed: null,
                        child: Text(AppStrings.familyCreateInvite),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.familyMemberLimit,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  )
                : LoadingButton(
                    label: AppStrings.familyCreateInvite,
                    isLoading: _busy,
                    onPressed: _createInvite,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _navCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String path,
  }) {
    return Card(
      child: ListTile(
        leading: IconBadge(icon: icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(path),
      ),
    );
  }
}
