import 'dart:convert';

import '../core/constants/app_strings.dart';
import '../models/audit_entry.dart';

/// Denetim kaydında değişen tek bir alan.
class AuditChange {
  const AuditChange({
    required this.field,
    required this.oldValue,
    required this.newValue,
  });

  /// Türkçe alan etiketi.
  final String field;

  /// Biçimlendirilmiş eski değer; eklemede null.
  final String? oldValue;

  /// Biçimlendirilmiş yeni değer; silmede null.
  final String? newValue;
}

const _hiddenFields = {
  'id',
  'created_at',
  'updated_at',
  'assigned_at',
  'assigned_by',
  'reviewed_at',
  'reviewed_by',
  'user_id',
};

String auditTableLabel(String table) => switch (table) {
  'user_roles' => AppStrings.auditTableUserRoles,
  'detection_rules' => AppStrings.auditTableRules,
  'brands' => AppStrings.auditTableBrands,
  'brand_domains' => AppStrings.auditTableBrandDomains,
  'categories' => AppStrings.auditTableCategories,
  'trusted_domain_suggestions' => AppStrings.auditTableSuggestions,
  'kul_answers' => AppStrings.auditTableKulAnswers,
  'game_fake_domains' => AppStrings.auditTableGameFakes,
  _ => table,
};

String auditActionLabel(String action) => switch (action) {
  'insert' => AppStrings.auditInserted,
  'update' => AppStrings.auditUpdated,
  'delete' => AppStrings.auditDeleted,
  _ => action,
};

String auditFieldLabel(String field, {String? table}) => switch (field) {
  'domain' when table == 'game_fake_domains' => AppStrings.auditFieldGameDomain,
  'trick' => AppStrings.auditFieldTrick,
  'reason' => AppStrings.auditFieldReason,
  'name' => AppStrings.auditFieldName,
  'description' => AppStrings.auditFieldDescription,
  'weight' => AppStrings.auditFieldWeight,
  'is_active' => AppStrings.auditFieldActive,
  'parameters' => AppStrings.auditFieldParameters,
  'keywords' => AppStrings.auditFieldKeywords,
  'category_id' => AppStrings.auditFieldCategory,
  'brand_id' => AppStrings.auditFieldBrand,
  'domain' => AppStrings.auditFieldDomain,
  'role_id' => AppStrings.auditFieldRole,
  'status' => AppStrings.auditFieldStatus,
  'code' => AppStrings.auditFieldCode,
  'title' => AppStrings.auditFieldTitle,
  'mood' => AppStrings.auditFieldMood,
  'action' => AppStrings.auditFieldAction,
  'roles' => AppStrings.auditFieldRoles,
  'sort_order' => AppStrings.auditFieldSortOrder,
  'examples' => AppStrings.auditFieldExamples,
  'answer' => AppStrings.auditFieldAnswer,
  'category' => AppStrings.auditFieldCategory,
  _ => field,
};

String formatAuditValue(
  String field,
  Object? value, {
  Map<int, String> roleNames = const {},
  Map<int, String> brandNames = const {},
  Map<int, String> categoryNames = const {},
}) => switch (value) {
  null => '–',
  bool() => value ? AppStrings.auditYes : AppStrings.auditNo,
  List() => value.join(', '),
  Map() => jsonEncode(value),
  int() when field == 'role_id' => roleNames[value] ?? '$value',
  int() when field == 'brand_id' => brandNames[value] ?? '$value',
  int() when field == 'category_id' => categoryNames[value] ?? '$value',
  _ => value.toString(),
};

/// Kayıtta gösterilecek alanları, haritadaki sırayla döndürür.
List<AuditChange> auditChanges(
  AuditEntry entry, {
  Map<int, String> roleNames = const {},
  Map<int, String> brandNames = const {},
  Map<int, String> categoryNames = const {},
}) {
  final before = entry.details['old'] as Map? ?? const {};
  final after = entry.details['new'] as Map? ?? const {};
  final source = entry.action == 'delete' ? before : after;

  String format(String field, Object? value) => formatAuditValue(
    field,
    value,
    roleNames: roleNames,
    brandNames: brandNames,
    categoryNames: categoryNames,
  );

  final changes = <AuditChange>[];
  for (final field in source.keys.cast<String>()) {
    if (_hiddenFields.contains(field)) continue;
    final changed = entry.action == 'update'
        ? jsonEncode(before[field]) != jsonEncode(after[field])
        : source[field] != null;
    if (!changed) continue;
    changes.add(
      AuditChange(
        field: auditFieldLabel(field, table: entry.targetTable),
        oldValue: entry.action == 'insert'
            ? null
            : format(field, before[field]),
        newValue: entry.action == 'delete' ? null : format(field, after[field]),
      ),
    );
  }
  return changes;
}
