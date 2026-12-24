class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.actorName,
    required this.action,
    required this.targetTable,
    required this.targetId,
    required this.details,
    required this.createdAt,
  });

  factory AuditEntry.fromJson(Map<String, dynamic> json) => AuditEntry(
    id: json['id'] as int,
    actorName:
        (json['actor'] as Map<String, dynamic>?)?['full_name'] as String?,
    action: json['action'] as String,
    targetTable: json['target_table'] as String,
    targetId: json['target_id'] as String?,
    details: Map<String, dynamic>.from(json['details'] as Map? ?? const {}),
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final int id;
  final String? actorName;

  /// `insert`, `update` veya `delete`.
  final String action;
  final String targetTable;
  final String? targetId;
  final Map<String, dynamic> details;
  final DateTime createdAt;
}
