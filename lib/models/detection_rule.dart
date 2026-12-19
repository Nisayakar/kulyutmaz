class DetectionRule {
  const DetectionRule({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.weight,
    required this.parameters,
    required this.isActive,
  });

  factory DetectionRule.fromJson(Map<String, dynamic> json) => DetectionRule(
    id: json['id'] as int,
    code: json['code'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    weight: json['weight'] as int,
    parameters: json['parameters'] as Map<String, dynamic>,
    isActive: json['is_active'] as bool,
  );

  final int id;
  final String code;
  final String name;
  final String description;
  final int weight;
  final Map<String, dynamic> parameters;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'description': description,
    'weight': weight,
    'parameters': parameters,
    'is_active': isActive,
  };
}
