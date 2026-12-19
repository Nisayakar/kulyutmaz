import 'risk_level.dart';
import 'rule_hit.dart';

class AnalysisResult {
  const AnalysisResult({
    required this.score,
    required this.level,
    required this.hits,
    required this.linkHosts,
    required this.brandId,
    required this.categoryId,
    required this.ruleSetVersion,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) => AnalysisResult(
    score: json['score'] as int,
    level: RiskLevel.fromCode(json['level'] as String)!,
    hits: [
      for (final hit in json['hits'] as List<dynamic>)
        RuleHit.fromJson(hit as Map<String, dynamic>),
    ],
    linkHosts: (json['link_hosts'] as List<dynamic>).cast<String>().toList(),
    brandId: json['brand_id'] as int?,
    categoryId: json['category_id'] as int?,
    ruleSetVersion: json['rule_set_version'] as int,
  );

  final int score;
  final RiskLevel level;
  final List<RuleHit> hits;
  final List<String> linkHosts;
  final int? brandId;
  final int? categoryId;
  final int ruleSetVersion;

  Map<String, dynamic> toJson() => {
    'score': score,
    'level': level.code,
    'hits': [for (final hit in hits) hit.toJson()],
    'link_hosts': linkHosts,
    'brand_id': brandId,
    'category_id': categoryId,
    'rule_set_version': ruleSetVersion,
  };
}
