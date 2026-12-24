class AdminCategory {
  const AdminCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.isActive,
  });

  factory AdminCategory.fromJson(Map<String, dynamic> json) => AdminCategory(
    id: json['id'] as int,
    name: json['name'] as String,
    description: json['description'] as String?,
    isActive: json['is_active'] as bool,
  );

  final int id;
  final String name;
  final String? description;
  final bool isActive;
}
