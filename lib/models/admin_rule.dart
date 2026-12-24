class AdminRule {
  const AdminRule({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.weight,
    required this.isActive,
    required this.parameters,
    required this.updatedAt,
  });

  factory AdminRule.fromJson(Map<String, dynamic> json) => AdminRule(
    id: json['id'] as int,
    code: json['code'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    weight: json['weight'] as int,
    isActive: json['is_active'] as bool,
    parameters: Map<String, dynamic>.from(
      json['parameters'] as Map? ?? const {},
    ),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  final int id;
  final String code;
  final String name;
  final String description;
  final int weight;
  final bool isActive;
  final Map<String, dynamic> parameters;
  final DateTime updatedAt;
}
