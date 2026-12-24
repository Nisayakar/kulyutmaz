import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/admin_brand.dart';
import '../models/admin_category.dart';
import '../models/admin_rule.dart';
import '../models/admin_suggestion.dart';
import '../models/admin_user.dart';
import '../models/admin_user_detail.dart';
import '../models/admin_user_filter.dart';
import '../models/audit_entry.dart';
import '../repositories/admin_repository.dart';
import '../services/admin_input.dart';
import 'rule_set_provider.dart';
import 'supabase_provider.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(supabaseClientProvider)),
);

final adminUserCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(adminRepositoryProvider).countUsers(),
  retry: (retryCount, error) => null,
);

final pendingSuggestionCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(adminRepositoryProvider).countPendingSuggestions(),
  retry: (retryCount, error) => null,
);

final adminRuleSetVersionProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(ruleSetRepositoryProvider).fetchLatestVersion(),
  retry: (retryCount, error) => null,
);

class AdminUserFilterNotifier extends Notifier<AdminUserFilter> {
  @override
  AdminUserFilter build() => const AdminUserFilter();

  void _set(AdminUserFilter next) {
    if (next != state) state = next;
  }

  void setQuery(String raw) => _set(
    AdminUserFilter(query: normalizeSearchQuery(raw), roleCode: state.roleCode),
  );

  void setRole(String? code) =>
      _set(AdminUserFilter(query: state.query, roleCode: code));
}

final adminUserFilterProvider =
    NotifierProvider.autoDispose<AdminUserFilterNotifier, AdminUserFilter>(
      AdminUserFilterNotifier.new,
    );

final adminUsersProvider = FutureProvider.autoDispose<List<AdminUser>>((ref) {
  final filter = ref.watch(adminUserFilterProvider);
  return ref
      .watch(adminRepositoryProvider)
      .listUsers(query: filter.query, roleCode: filter.roleCode);
}, retry: (retryCount, error) => null);

final adminUserProvider = FutureProvider.autoDispose
    .family<AdminUserDetail?, String>(
      (ref, id) => ref.watch(adminRepositoryProvider).getUser(id),
      retry: (retryCount, error) => null,
    );

final adminSuggestionsProvider = FutureProvider.autoDispose
    .family<List<AdminSuggestion>, bool>(
      (ref, pending) =>
          ref.watch(adminRepositoryProvider).fetchSuggestions(pending: pending),
      retry: (retryCount, error) => null,
    );

final adminBrandsProvider = FutureProvider.autoDispose<List<AdminBrand>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchBrands(),
  retry: (retryCount, error) => null,
);

final adminBrandProvider = FutureProvider.autoDispose.family<AdminBrand?, int>(
  (ref, id) => ref.watch(adminRepositoryProvider).fetchBrand(id),
  retry: (retryCount, error) => null,
);

final adminRulesProvider = FutureProvider.autoDispose<List<AdminRule>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchRules(),
  retry: (retryCount, error) => null,
);

final adminRuleProvider = FutureProvider.autoDispose.family<AdminRule?, int>(
  (ref, id) => ref.watch(adminRepositoryProvider).fetchRule(id),
  retry: (retryCount, error) => null,
);

final adminCategoriesProvider = FutureProvider.autoDispose<List<AdminCategory>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchCategories(),
  retry: (retryCount, error) => null,
);

final adminRoleNamesProvider = FutureProvider.autoDispose<Map<int, String>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchRoleNames(),
  retry: (retryCount, error) => null,
);

class AdminAuditTableNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setTable(String? table) => state = table;
}

final adminAuditTableProvider =
    NotifierProvider.autoDispose<AdminAuditTableNotifier, String?>(
      AdminAuditTableNotifier.new,
    );

final adminAuditLogsProvider = FutureProvider.autoDispose<List<AuditEntry>>(
  (ref) => ref
      .watch(adminRepositoryProvider)
      .fetchAuditLogs(table: ref.watch(adminAuditTableProvider)),
  retry: (retryCount, error) => null,
);

/// Bir yazmadan sonra admin ekranlarındaki verileri yeniletir.
void invalidateAdminData(ProviderContainer container) => container
  ..invalidate(adminUserCountProvider)
  ..invalidate(pendingSuggestionCountProvider)
  ..invalidate(adminRuleSetVersionProvider)
  ..invalidate(adminUsersProvider)
  ..invalidate(adminUserProvider)
  ..invalidate(adminSuggestionsProvider)
  ..invalidate(adminBrandsProvider)
  ..invalidate(adminBrandProvider)
  ..invalidate(adminRulesProvider)
  ..invalidate(adminRuleProvider)
  ..invalidate(adminCategoriesProvider)
  ..invalidate(adminRoleNamesProvider)
  ..invalidate(adminAuditLogsProvider);
