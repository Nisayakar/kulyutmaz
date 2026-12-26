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
import '../../widgets/initials_avatar.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_title.dart';
import '../../widgets/user_bottom_nav.dart';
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
      extendBody: true,
      bottomNavigationBar: const UserBottomNav(current: UserTab.family),
      // İçerik, yüzen alt menünün arkasından kayar.
      body: SafeArea(bottom: false, child: _body()),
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
      return const SafeArea(top: false, child: LoadingView());
    }
    for (final value in values) {
      if (value.hasError) {
        return SafeArea(
          top: false,
          child: ErrorView(
            message: errorMessage(value.error),
            onRetry: () => ref
              ..invalidate(familyMembersProvider)
              ..invalidate(familyInvitesProvider),
          ),
        );
      }
    }
    return _content(members.requireValue, invites.requireValue);
  }

  Widget _content(List<FamilyPerson> members, List<FamilyInvite> invites) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          UserBottomNav.contentSpace(context),
        ),
        children: [
          const KulBubble(
            mood: KulMood.happy,
            mascotSize: 88,
            text: AppStrings.familyInfo,
          ),
          SectionTitle(AppStrings.familyMembersSection(members.length)),
          _membersCard(members),
          const SectionTitle(AppStrings.familyInvitesSection),
          ..._inviteSection(invites, isFull: members.length >= _maxMembers),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _navRow(
                  icon: Icons.send_outlined,
                  title: AppStrings.familySentTitle,
                  subtitle: AppStrings.familySentSubtitle,
                  path: '/home/family/sent',
                ),
                const Divider(height: 1),
                _navRow(
                  icon: Icons.key_outlined,
                  title: AppStrings.familyJoinCardTitle,
                  subtitle: AppStrings.familyJoinCardSubtitle,
                  path: '/home/join-family',
                ),
              ],
            ),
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
          for (final (index, person) in members.indexed) ...[
            if (index > 0) const Divider(height: 1),
            ListTile(
              leading: InitialsAvatar(name: person.fullName),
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
        ],
      ),
    );
  }

  List<Widget> _inviteSection(
    List<FamilyInvite> invites, {
    required bool isFull,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();

    return [
      if (invites.isEmpty)
        Text(AppStrings.familyNoInvite, style: textTheme.bodyMedium),
      for (final (index, invite) in invites.indexed) ...[
        if (index > 0) const SizedBox(height: 12),
        _inviteBox(invite, now),
      ],
      const SizedBox(height: 12),
      if (isFull) ...[
        const FilledButton(
          onPressed: null,
          child: Text(AppStrings.familyCreateInvite),
        ),
        const SizedBox(height: 8),
        Text(AppStrings.familyMemberLimit, style: textTheme.bodySmall),
      ] else
        LoadingButton(
          label: AppStrings.familyCreateInvite,
          isLoading: _busy,
          onPressed: _createInvite,
        ),
    ];
  }

  Widget _inviteBox(FamilyInvite invite, DateTime now) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.familyCodeHeading,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: accent,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: accent,
                tooltip: AppStrings.familyDeleteTooltip,
                onPressed: _busy ? null : () => _deleteInvite(invite),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(
            invite.code,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(inviteExpiryText(invite, now), style: theme.textTheme.bodySmall),
          if (!invite.isExpiredAt(now)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.share_outlined),
                    label: const Text(AppStrings.familyShareTooltip),
                    onPressed: () => _shareInvite(invite),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.copy),
                    label: const Text(AppStrings.familyCopyTooltip),
                    onPressed: () => _copyInvite(invite),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _navRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String path,
  }) {
    return ListTile(
      leading: IconBadge(icon: icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(path),
    );
  }
}
