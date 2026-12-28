import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/error_message.dart';
import '../core/utils/name_utils.dart';
import '../core/utils/network_error.dart';
import '../core/utils/snack_bar_helper.dart';
import '../models/app_role.dart';
import '../models/user_profile.dart';
import '../providers/auth_provider.dart';
import '../screens/account/notification_bell_button.dart';
import 'error_view.dart';
import 'fade_slide_in.dart';
import 'hero_card.dart';
import 'icon_badge.dart';
import 'kul_mascot.dart';
import 'loading_view.dart';
import 'round_icon_button.dart';
import 'user_bottom_nav.dart';

class RoleHomeScaffold extends ConsumerWidget {
  const RoleHomeScaffold({
    super.key,
    required this.title,
    this.children = const [],
    this.hero,
    this.bottomNavigationBar,
    this.overlay,
    this.showHowItWorks = true,
  });

  /// [overlay] varken listenin altında bırakılan ek boşluk.
  static const _overlaySpace = 96.0;

  final String title;

  /// Karşılama alanının altında gösterilen role özel kartlar.
  final List<Widget> children;

  /// Verilmezse rol adı ve şehri gösteren karşılama kartı kullanılır.
  final Widget? hero;

  final Widget? bottomNavigationBar;

  /// İçeriğin üstünde duran katman (ana sayfadaki Kül).
  final Widget? overlay;

  /// Listenin sonuna "Tespit nasıl çalışır?" kartı eklenir.
  final bool showHowItWorks;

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
    final hasNav = bottomNavigationBar != null;

    // Profil yüklenemese de çıkış yapılabilmelidir.
    Widget withSignOut(Widget child) => Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: _signOutButton(context, ref),
          ),
        ),
        Expanded(child: child),
      ],
    );

    final overlay = this.overlay;
    // İnternet yoksa ana sayfa gizlenmez. Arka plandaki yeniden okumada hata
    // korunduğu için sayfa yükleniyor görünümüne dönmez.
    final offline = profile.hasError && isNetworkError(profile.error!);
    final content = SafeArea(
      bottom: !hasNav,
      child: offline
          ? _content(context, ref, profile.value, role, offline: true)
          : profile.when(
              skipLoadingOnRefresh: false,
              loading: () => withSignOut(const LoadingView()),
              error: (error, _) => withSignOut(
                ErrorView(
                  message: errorMessage(error),
                  onRetry: () => ref.invalidate(currentProfileProvider),
                ),
              ),
              data: (data) => data == null
                  ? withSignOut(const LoadingView())
                  : _content(context, ref, data, role),
            ),
    );

    return Scaffold(
      extendBody: hasNav,
      bottomNavigationBar: bottomNavigationBar,
      body: overlay == null
          ? content
          : Stack(
              children: [
                content,
                Positioned.fill(child: overlay),
              ],
            ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    UserProfile? profile,
    AppRole? role, {
    bool offline = false,
  }) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        (bottomNavigationBar == null
                ? 24
                : UserBottomNav.contentSpace(context)) +
            (overlay == null ? 0 : _overlaySpace),
      ),
      children: [
        _header(context, ref, profile?.fullName, role),
        const SizedBox(height: 16),
        if (offline) ...[
          _offlineNotice(context, ref),
          const SizedBox(height: 12),
        ],
        hero ?? _roleHero(context, profile?.cityName, role),
        for (final (index, child) in children.indexed) ...[
          const SizedBox(height: 12),
          FadeSlideIn(index: index + 1, child: child),
        ],
        if (showHowItWorks) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const IconBadge(icon: Icons.fact_check_outlined),
              title: const Text(AppStrings.howItWorksTitle),
              subtitle: const Text(AppStrings.howItWorksSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/how-it-works'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _header(
    BuildContext context,
    WidgetRef ref,
    String? fullName,
    AppRole? role,
  ) {
    final theme = Theme.of(context);
    final greeting = fullName == null
        ? AppStrings.homeGreetingNoName
        : AppStrings.homeGreeting(firstNameOf(fullName));

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              label: '$title. $greeting',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatHomeDate(DateTime.now()),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  // Büyük yazı ölçeğinde kesilmez, küçülerek sığar.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      greeting,
                      style: theme.textTheme.headlineSmall,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (role != null) ...[
            NotificationBellButton(basePath: role.homePath),
            const SizedBox(width: 8),
            IconButton(
              tooltip: AppStrings.profileTitle,
              style: IconButton.styleFrom(
                backgroundColor: KulPalette.iris,
                fixedSize: const Size.square(48),
              ),
              icon: fullName == null
                  ? const Icon(Icons.person_outline, color: KulPalette.pupil)
                  : Text(
                      initialsOf(fullName),
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: KulPalette.pupil,
                      ),
                    ),
              onPressed: () => context.push('${role.homePath}/profile'),
            ),
            const SizedBox(width: 8),
          ],
          _signOutButton(context, ref),
        ],
      ),
    );
  }

  Widget _offlineNotice(BuildContext context, WidgetRef ref) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded),
          const SizedBox(width: 12),
          const Expanded(child: Text(AppStrings.offlineHomeNotice)),
          TextButton(
            onPressed: () => ref
              ..invalidate(currentProfileProvider)
              ..invalidate(roleStateProvider),
            child: const Text(AppStrings.retry),
          ),
        ],
      ),
    ),
  );

  Widget _signOutButton(BuildContext context, WidgetRef ref) => RoundIconButton(
    icon: Icons.logout,
    tooltip: 'Çıkış yap',
    onPressed: () => _confirmSignOut(context, ref),
  );

  Widget _roleHero(BuildContext context, String? cityName, AppRole? role) {
    final detailColor = Colors.white.withValues(alpha: 0.9);

    return HeroCard(
      trailing: const KulMascot(mood: KulMood.calm, size: 120, showHalo: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (role != null)
            Text(
              role.label,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
          if (cityName != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on_outlined, color: detailColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(cityName, style: TextStyle(color: detailColor)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
