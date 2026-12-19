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

  final int score;
  final RiskLevel level;
  final List<RuleHit> hits;
  final List<String> linkHosts;
  final int? brandId;
  final int? categoryId;
  final int ruleSetVersion;
}
