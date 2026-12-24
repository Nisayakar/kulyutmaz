/// Marka ekleme ve güncelleme girdisi.
class BrandInput {
  const BrandInput({
    required this.name,
    required this.categoryId,
    required this.keywords,
    required this.isActive,
  });

  final String name;
  final int categoryId;
  final List<String> keywords;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'category_id': categoryId,
    'keywords': keywords,
    'is_active': isActive,
  };
}

/// Tespit kuralı güncelleme girdisi.
class RuleInput {
  const RuleInput({
    required this.name,
    required this.description,
    required this.weight,
    required this.isActive,
    required this.parameters,
  });

  final String name;
  final String description;
  final int weight;
  final bool isActive;
  final Map<String, dynamic> parameters;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'description': description.trim(),
    'weight': weight,
    'is_active': isActive,
    'parameters': parameters,
  };
}

/// Kategori ekleme ve güncelleme girdisi.
class CategoryInput {
  const CategoryInput({
    required this.name,
    required this.description,
    required this.isActive,
  });

  final String name;
  final String? description;
  final bool isActive;

  Map<String, dynamic> toJson() {
    final text = description?.trim() ?? '';
    return {
      'name': name.trim(),
      'description': text.isEmpty ? null : text,
      'is_active': isActive,
    };
  }
}
