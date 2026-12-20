import 'campaign_status.dart';
import 'risk_level.dart';

class ReportedRule {
  const ReportedRule({required this.name, required this.points});

  final String name;
  final int points;
}

class MyReport {
  const MyReport({
    required this.id,
    required this.createdAt,
    required this.maskedText,
    required this.riskScore,
    required this.riskLevel,
    required this.status,
    required this.verifiedBy,
    required this.uniqueReporterCount,
    required this.rules,
  });

  factory MyReport.fromJson(Map<String, dynamic> json) {
    final score = json['risk_score'] as int;
    final campaign = json['campaign'] as Map<String, dynamic>?;
    final rules = [
      for (final hit in json['report_rule_hits'] as List<dynamic>)
        ReportedRule(
          name:
              ((hit as Map<String, dynamic>)['rule']
                      as Map<String, dynamic>?)?['name']
                  as String? ??
              '',
          points: hit['points'] as int,
        ),
    ]..sort((a, b) => b.points.compareTo(a.points));

    return MyReport(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      maskedText: json['masked_text'] as String,
      riskScore: score,
      riskLevel:
          RiskLevel.fromCode(json['risk_level'] as String?) ??
          RiskLevel.fromScore(score),
      status: CampaignStatus.fromCode(campaign?['status'] as String?),
      verifiedBy: campaign?['verified_by'] as String?,
      uniqueReporterCount: campaign?['unique_reporter_count'] as int? ?? 1,
      rules: rules,
    );
  }

  final String id;
  final DateTime createdAt;
  final String maskedText;
  final int riskScore;
  final RiskLevel riskLevel;
  final CampaignStatus status;
  final String? verifiedBy;
  final int uniqueReporterCount;
  final List<ReportedRule> rules;
}
