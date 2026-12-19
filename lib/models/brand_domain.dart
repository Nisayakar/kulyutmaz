class BrandDomain {
  const BrandDomain({required this.brandId, required this.domain});

  factory BrandDomain.fromJson(Map<String, dynamic> json) => BrandDomain(
    brandId: json['brand_id'] as int,
    domain: json['domain'] as String,
  );

  final int brandId;
  final String domain;

  Map<String, dynamic> toJson() => {'brand_id': brandId, 'domain': domain};
}
