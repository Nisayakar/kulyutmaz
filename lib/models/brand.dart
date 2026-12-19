class Brand {
  const Brand({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.keywords,
    required this.isActive,
  });

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
    id: json['id'] as int,
    name: json['name'] as String,
    categoryId: json['category_id'] as int,
    keywords: (json['keywords'] as List<dynamic>).cast<String>().toList(),
    isActive: json['is_active'] as bool,
  );

  final int id;
  final String name;
  final int categoryId;
  final List<String> keywords;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category_id': categoryId,
    'keywords': keywords,
    'is_active': isActive,
  };
}
