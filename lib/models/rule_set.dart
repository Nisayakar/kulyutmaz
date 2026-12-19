import 'brand.dart';
import 'brand_domain.dart';
import 'detection_rule.dart';

class RuleSet {
  const RuleSet({
    required this.version,
    required this.rules,
    required this.brands,
    required this.domains,
    required this.fetchedAt,
  });

  factory RuleSet.fromJson(Map<String, dynamic> json) => RuleSet(
    version: json['version'] as int,
    rules: _list(json['rules'], DetectionRule.fromJson),
    brands: _list(json['brands'], Brand.fromJson),
    domains: _list(json['domains'], BrandDomain.fromJson),
    fetchedAt: DateTime.parse(json['fetched_at'] as String),
  );

  final int version;
  final List<DetectionRule> rules;
  final List<Brand> brands;
  final List<BrandDomain> domains;
  final DateTime fetchedAt;

  Map<String, dynamic> toJson() => {
    'version': version,
    'rules': [for (final rule in rules) rule.toJson()],
    'brands': [for (final brand in brands) brand.toJson()],
    'domains': [for (final domain in domains) domain.toJson()],
    'fetched_at': fetchedAt.toIso8601String(),
  };

  static List<T> _list<T>(
    Object? json,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final item in json as List<dynamic>)
      fromJson(item as Map<String, dynamic>),
  ];
}
