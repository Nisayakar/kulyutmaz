import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/rpc_error_mapper.dart';
import '../models/admin_brand.dart';
import '../models/admin_category.dart';
import '../models/admin_inputs.dart';
import '../models/admin_rule.dart';
import '../models/admin_suggestion.dart';
import '../models/admin_user.dart';
import '../models/admin_user_detail.dart';
import '../models/app_role.dart';
import '../models/audit_entry.dart';

const _suggestionSelect =
    'id, domain, status, brand_id, created_at, reviewed_at, '
    'brand:brands(name), '
    'suggester:profiles!trusted_domain_suggestions_suggested_by_fkey(full_name)';

const _brandSelect =
    'id, name, category_id, keywords, is_active, category:categories(name), '
    'brand_domains(id, domain)';

const _ruleSelect =
    'id, code, name, description, weight, is_active, parameters, updated_at';

class AdminRepository {
  const AdminRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw mapRpcError(error);
    }
  }

  /// Satır dönmediyse kayıt yoktur veya yazma yetkisi yoktur.
  void _requireRows(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) throw const AppException(AppStrings.notFound);
  }

  Future<List<AdminUser>> listUsers({String? query, String? roleCode}) =>
      _guard(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'admin_list_users',
          params: {
            'p_query': query,
            'p_role': roleCode,
            'p_limit': 50,
            'p_offset': 0,
          },
        );
        return [
          for (final row in rows)
            AdminUser.fromJson(row as Map<String, dynamic>),
        ];
      });

  Future<AdminUserDetail?> getUser(String id) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>?>(
      'admin_get_user',
      params: {'p_user_id': id},
    );
    return json == null ? null : AdminUserDetail.fromJson(json);
  });

  Future<int> countUsers() =>
      _guard(() => _client.from('profiles').count(CountOption.exact));

  Future<List<AdminSuggestion>> fetchSuggestions({required bool pending}) =>
      _guard(() async {
        final query = _client
            .from('trusted_domain_suggestions')
            .select(_suggestionSelect);
        final rows = pending
            ? await query
                  .eq('status', 'pending')
                  .order('created_at', ascending: true)
                  .limit(100)
            : await query
                  .neq('status', 'pending')
                  .order('reviewed_at', ascending: false)
                  .limit(50);
        return [for (final row in rows) AdminSuggestion.fromJson(row)];
      });

  Future<int> countPendingSuggestions() => _guard(
    () => _client
        .from('trusted_domain_suggestions')
        .count(CountOption.exact)
        .eq('status', 'pending'),
  );

  Future<List<AdminBrand>> fetchBrands() => _guard(() async {
    final rows = await _client
        .from('brands')
        .select(_brandSelect)
        .order('name', ascending: true);
    return [for (final row in rows) AdminBrand.fromJson(row)];
  });

  Future<AdminBrand?> fetchBrand(int id) => _guard(() async {
    final row = await _client
        .from('brands')
        .select(_brandSelect)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : AdminBrand.fromJson(row);
  });

  Future<List<AdminRule>> fetchRules() => _guard(() async {
    final rows = await _client
        .from('detection_rules')
        .select(_ruleSelect)
        .order('id', ascending: true);
    return [for (final row in rows) AdminRule.fromJson(row)];
  });

  Future<AdminRule?> fetchRule(int id) => _guard(() async {
    final row = await _client
        .from('detection_rules')
        .select(_ruleSelect)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : AdminRule.fromJson(row);
  });

  Future<List<AdminCategory>> fetchCategories() => _guard(() async {
    final rows = await _client
        .from('categories')
        .select('id, name, description, is_active')
        .order('name', ascending: true);
    return [for (final row in rows) AdminCategory.fromJson(row)];
  });

  Future<Map<int, String>> fetchRoleNames() => _guard(() async {
    final rows = await _client.from('roles').select('id, name');
    return {for (final row in rows) row['id'] as int: row['name'] as String};
  });

  Future<List<AuditEntry>> fetchAuditLogs({String? table}) => _guard(() async {
    var query = _client
        .from('audit_logs')
        .select(
          'id, action, target_table, target_id, details, created_at, '
          'actor:profiles(full_name)',
        );
    if (table != null) query = query.eq('target_table', table);
    final rows = await query.order('id', ascending: false).limit(100);
    return [for (final row in rows) AuditEntry.fromJson(row)];
  });

  /// Rol değiştiyse `true` döner.
  Future<bool> setUserRole(String userId, AppRole role) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'admin_set_user_role',
      params: {'p_user_id': userId, 'p_role_code': role.code},
    );
    return json['changed'] as bool;
  });

  /// Hesap durumu değiştiyse `true` döner.
  Future<bool> setUserActive(String userId, bool active) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'admin_set_user_active',
      params: {'p_user_id': userId, 'p_active': active},
    );
    return json['changed'] as bool;
  });

  Future<void> reviewSuggestion(
    String id, {
    required bool approve,
    int? brandId,
  }) => _guard(
    () => _client.rpc<dynamic>(
      'admin_review_suggestion',
      params: {
        'p_suggestion_id': id,
        'p_approve': approve,
        'p_brand_id': brandId,
      },
    ),
  );

  Future<int> createBrand(BrandInput input) => _guard(() async {
    final row = await _client
        .from('brands')
        .insert(input.toJson())
        .select('id')
        .single();
    return row['id'] as int;
  });

  Future<void> updateBrand(int id, BrandInput input) => _guard(() async {
    _requireRows(
      await _client
          .from('brands')
          .update(input.toJson())
          .eq('id', id)
          .select('id'),
    );
  });

  Future<void> addBrandDomain(int brandId, String domain) => _guard(
    () => _client.from('brand_domains').insert({
      'brand_id': brandId,
      'domain': domain,
    }),
  );

  Future<void> deleteBrandDomain(int id) => _guard(() async {
    _requireRows(
      await _client.from('brand_domains').delete().eq('id', id).select('id'),
    );
  });

  Future<void> updateRule(int id, RuleInput input) => _guard(() async {
    _requireRows(
      await _client
          .from('detection_rules')
          .update(input.toJson())
          .eq('id', id)
          .select('id'),
    );
  });

  Future<void> createCategory(CategoryInput input) =>
      _guard(() => _client.from('categories').insert(input.toJson()));

  Future<void> updateCategory(int id, CategoryInput input) => _guard(() async {
    _requireRows(
      await _client
          .from('categories')
          .update(input.toJson())
          .eq('id', id)
          .select('id'),
    );
  });
}
