import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/audit_entry.dart';
import '../../services/audit_format.dart';

/// Bir denetim kaydının değişen alanlarını gösteren alt sayfa.
class AuditDetailSheet extends StatelessWidget {
  const AuditDetailSheet({
    super.key,
    required this.entry,
    required this.roleNames,
    required this.brandNames,
    required this.categoryNames,
  });

  final AuditEntry entry;
  final Map<int, String> roleNames;
  final Map<int, String> brandNames;
  final Map<int, String> categoryNames;

  /// Liste öğesi ve ayrıntı aynı başlığı kullanır.
  static String titleOf(AuditEntry entry) =>
      '${auditTableLabel(entry.targetTable)} · '
      '${auditActionLabel(entry.action)}';

  static String subtitleOf(AuditEntry entry) =>
      '${entry.actorName ?? AppStrings.auditSystemActor} · '
      '${formatDateTime(entry.createdAt)}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final changes = auditChanges(
      entry,
      roleNames: roleNames,
      brandNames: brandNames,
      categoryNames: categoryNames,
    );
    final targetId = entry.targetId;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titleOf(entry), style: textTheme.titleMedium),
              Text(subtitleOf(entry), style: textTheme.bodySmall),
              if (targetId != null)
                Text(
                  '${AppStrings.auditTargetLabel}: $targetId',
                  style: textTheme.bodySmall,
                ),
              const SizedBox(height: 16),
              if (changes.isEmpty) const Text(AppStrings.auditNoChange),
              for (final change in changes) ...[
                Text(
                  change.field,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  [?change.oldValue, ?change.newValue].join(' → '),
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
