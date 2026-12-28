import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../models/risk_level.dart';
import '../../providers/admin_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/kul_provider.dart';
import '../../widgets/home_nav_tile.dart';
import '../../widgets/role_home_scaffold.dart';
import '../admin/admin_nav_card.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  /// Yüklenirken veya hatada alt yazı gösterilmez.
  String? _subtitle<T>(AsyncValue<T> value, String Function(T data) format) {
    final data = value.value;
    return value.hasError || data == null ? null : format(data);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void refreshCounts() => ref
      ..invalidate(adminUserCountProvider)
      ..invalidate(pendingSuggestionCountProvider)
      ..invalidate(adminRuleSetVersionProvider)
      ..invalidate(adminBrandsProvider)
      ..invalidate(adminCategoriesProvider)
      ..invalidate(adminKulAnswersProvider)
      ..invalidate(adminGameFakesProvider);

    final colorScheme = Theme.of(context).colorScheme;
    final neutral = colorScheme.surfaceContainerHigh;

    return RoleHomeScaffold(
      title: AppStrings.adminPanelTitle,
      children: [
        HomeNavGrid(
          tiles: [
            AdminNavCard(
              icon: Icons.people_outline,
              title: AppStrings.adminUsersTitle,
              subtitle: _subtitle(
                ref.watch(adminUserCountProvider),
                (count) => '$count ${AppStrings.adminUserCountSuffix}',
              ),
              path: '/admin/users',
              iconBackground: colorScheme.primaryContainer,
              onReturn: refreshCounts,
            ),
            AdminNavCard(
              icon: Icons.verified_outlined,
              title: AppStrings.adminSuggestionsTitle,
              subtitle: _subtitle(
                ref.watch(pendingSuggestionCountProvider),
                (count) => count > 0
                    ? '$count ${AppStrings.adminPendingSuggestionSuffix}'
                    : AppStrings.adminNoPendingSuggestion,
              ),
              path: '/admin/suggestions',
              iconBackground: riskLevelContainerColor(
                context,
                RiskLevel.medium,
              ),
              iconForeground: riskLevelColor(context, RiskLevel.medium),
              onReturn: refreshCounts,
            ),
            AdminNavCard(
              icon: Icons.rule,
              title: AppStrings.adminRulesTitle,
              subtitle: _subtitle(
                ref.watch(adminRuleSetVersionProvider),
                (version) => '${AppStrings.ruleSetVersion} $version',
              ),
              path: '/admin/rules',
              iconBackground: neutral,
              iconForeground: colorScheme.onSurface,
              onReturn: refreshCounts,
            ),
            AdminNavCard(
              icon: Icons.business_outlined,
              title: AppStrings.adminBrandsCardTitle,
              subtitle: _subtitle(
                ref.watch(adminBrandsProvider),
                (brands) =>
                    '${brands.length} ${AppStrings.adminBrandCountSuffix}',
              ),
              path: '/admin/brands',
              iconBackground: riskLevelContainerColor(context, RiskLevel.low),
              iconForeground: riskLevelColor(context, RiskLevel.low),
              onReturn: refreshCounts,
            ),
            AdminNavCard(
              icon: Icons.category_outlined,
              title: AppStrings.adminCategoriesTitle,
              subtitle: _subtitle(
                ref.watch(adminCategoriesProvider),
                (categories) =>
                    '${categories.length} ${AppStrings.adminCategoryCountSuffix}',
              ),
              path: '/admin/categories',
              iconBackground: neutral,
              iconForeground: colorScheme.onSurface,
              onReturn: refreshCounts,
            ),
            AdminNavCard(
              icon: Icons.history_edu_outlined,
              title: AppStrings.adminAuditTitle,
              subtitle: AppStrings.adminAuditSubtitle,
              path: '/admin/audit',
              iconBackground: neutral,
              iconForeground: colorScheme.onSurface,
              onReturn: refreshCounts,
            ),
            AdminNavCard(
              icon: Icons.chat_bubble_outline,
              title: AppStrings.kulAdminTitle,
              subtitle: ref
                  .watch(adminKulAnswersProvider)
                  .when(
                    loading: () => '…',
                    error: (_, _) => '',
                    data: (answers) =>
                        '${answers.length} ${AppStrings.kulAdminCountSuffix}',
                  ),
              path: '/admin/kul',
              iconBackground: colorScheme.primaryContainer,
              iconForeground: colorScheme.primary,
              onReturn: refreshCounts,
            ),
            AdminNavCard(
              icon: Icons.nights_stay_outlined,
              title: AppStrings.gameAdminTitle,
              subtitle: ref
                  .watch(adminGameFakesProvider)
                  .when(
                    loading: () => '…',
                    error: (_, _) => '',
                    data: (fakes) =>
                        '${fakes.length} ${AppStrings.gameAdminCountSuffix}',
                  ),
              path: '/admin/oyun',
              iconBackground: colorScheme.primaryContainer,
              iconForeground: colorScheme.primary,
              onReturn: refreshCounts,
            ),
          ],
        ),
      ],
    );
  }
}
