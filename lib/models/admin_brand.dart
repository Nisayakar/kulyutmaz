class AdminBrand {
  const AdminBrand({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.keywords,
    required this.isActive,
    required this.domains,
  });

  factory AdminBrand.fromJson(Map<String, dynamic> json) => AdminBrand(
    id: json['id'] as int,
    name: json['name'] as String,
    categoryId: json['category_id'] as int,
    categoryName:
        (json['category'] as Map<String, dynamic>?)?['name'] as String?,
    keywords: [
      for (final keyword in json['keywords'] as List<dynamic>? ?? const [])
        keyword as String,
    ],
    isActive: json['is_active'] as bool,
    domains: [
      for (final domain in json['brand_domains'] as List<dynamic>? ?? const [])
        AdminBrandDomain.fromJson(domain as Map<String, dynamic>),
    ]..sort((a, b) => a.domain.compareTo(b.domain)),
  );

  final int id;
  final String name;
  final int categoryId;
  final String? categoryName;
  final List<String> keywords;
  final bool isActive;
  final List<AdminBrandDomain> domains;
}

/// Bir markanın resmi alan adı.
class AdminBrandDomain {
  const AdminBrandDomain({required this.id, required this.domain});

  factory AdminBrandDomain.fromJson(Map<String, dynamic> json) =>
      AdminBrandDomain(id: json['id'] as int, domain: json['domain'] as String);

  final int id;
  final String domain;
}
