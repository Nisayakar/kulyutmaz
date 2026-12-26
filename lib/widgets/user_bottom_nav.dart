import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../providers/analysis_provider.dart';
import '../providers/family_provider.dart';
import '../providers/feed_provider.dart';
import '../providers/notification_provider.dart';
import 'user_tab_guard.dart';

enum UserTab { home, history, feed, family }

/// `user` rolünün yüzen alt menüsü.
class UserBottomNav extends ConsumerWidget {
  const UserBottomNav({super.key, required this.current});

  final UserTab current;

  static const _barHeight = 72.0;
  static const _buttonSize = 60.0;

  /// Orta düğmenin kutunun üstüne taşan kısmı.
  static const _buttonOverflow = 24.0;

  /// Alt menülü ekranların içerik altında bırakacağı boşluk.
  static double contentSpace(BuildContext context) =>
      110 + MediaQuery.viewPaddingOf(context).bottom;

  void _open(BuildContext context, WidgetRef ref, String path) {
    // Ana sayfanın sayıları tazelensin.
    ref
      ..invalidate(analysisHistoryProvider)
      ..invalidate(recentVerifiedCountProvider)
      ..invalidate(familyMembersProvider)
      ..invalidate(unreadNotificationCountProvider);
    context.go(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;

    Widget item(
      UserTab tab,
      IconData icon,
      IconData selectedIcon,
      String label,
      String path,
    ) {
      final selected = tab == current;
      return Expanded(
        child: _item(
          context,
          icon: selected ? selectedIcon : icon,
          label: label,
          selected: selected,
          onTap: selected ? null : () => _open(context, ref, path),
        ),
      );
    }

    final bar = Container(
      height: _barHeight,
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(26),
        border: isLight ? null : Border.all(color: colorScheme.outlineVariant),
        boxShadow: isLight
            ? const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ]
            : null,
      ),
    );

    return UserTabGuard(
      onLeave: () => _open(context, ref, '/home'),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          // Orta düğmenin taşan kısmı da dokunulabilsin diye yükseklik onu
          // kapsar.
          child: SizedBox(
            height: _barHeight + _buttonOverflow,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Stack(
                children: [
                  Positioned(left: 0, right: 0, bottom: 0, child: bar),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: _barHeight,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Row(
                        children: [
                          item(
                            UserTab.home,
                            Icons.home_outlined,
                            Icons.home_rounded,
                            AppStrings.navHome,
                            '/home',
                          ),
                          item(
                            UserTab.history,
                            Icons.history,
                            Icons.history_rounded,
                            AppStrings.navHistory,
                            '/home/history',
                          ),
                          const Expanded(child: SizedBox.shrink()),
                          item(
                            UserTab.feed,
                            Icons.shield_outlined,
                            Icons.shield_rounded,
                            AppStrings.navFeed,
                            '/home/feed',
                          ),
                          item(
                            UserTab.family,
                            Icons.family_restroom,
                            Icons.family_restroom,
                            AppStrings.familyTitle,
                            '/home/family',
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(child: _analyzeButton(context)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = selected
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: color,
                  ),
                ),
                // Seçili olmayanda da yer tutar, öğeler aynı hizada kalır.
                Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: selected ? colorScheme.primary : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _analyzeButton(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      width: _buttonSize,
      height: _buttonSize,
      decoration: BoxDecoration(
        color: primary,
        shape: BoxShape.circle,
        border: Border.all(color: theme.scaffoldBackgroundColor, width: 4),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.4),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 26,
        color: Colors.white,
        icon: const Icon(Icons.document_scanner_outlined),
        tooltip: AppStrings.analyzeCardTitle,
        onPressed: () => context.push('/home/analyze'),
      ),
    );
  }
}
