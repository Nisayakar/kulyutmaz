import 'campaign_status.dart';
import 'my_report.dart';
import 'risk_level.dart';

/// Kampanya incelemesinde gösterilen örnek ihbar; ihbar edenin kimliğini taşımaz.
class CampaignReport {
  const CampaignReport({
    required this.maskedText,
    required this.riskScore,
    required this.riskLevel,
    required this.createdAt,
    required this.rules,
  });

  factory CampaignReport.fromJson(Map<String, dynamic> json) {
    final score = json['risk_score'] as int;
    final rules = [
      for (final hit in json['report_rule_hits'] as List<dynamic>? ?? const [])
        ReportedRule(
          name:
              ((hit as Map<String, dynamic>)['rule']
                      as Map<String, dynamic>?)?['name']
                  as String? ??
              '',
          points: hit['points'] as int,
        ),
    ]..sort((a, b) => b.points.compareTo(a.points));

    return CampaignReport(
      maskedText: json['masked_text'] as String,
      riskScore: score,
      riskLevel:
          RiskLevel.fromCode(json['risk_level'] as String?) ??
          RiskLevel.fromScore(score),
      createdAt: DateTime.parse(json['created_at'] as String),
      rules: rules,
    );
  }

  final String maskedText;
  final int riskScore;
  final RiskLevel riskLevel;
  final DateTime createdAt;
  final List<ReportedRule> rules;
}

/// Bir kampanya üzerinde verilmiş analist kararı.
class CampaignReview {
  const CampaignReview({
    required this.decision,
    required this.note,
    required this.createdAt,
  });

  factory CampaignReview.fromJson(Map<String, dynamic> json) => CampaignReview(
    decision: json['decision'] as String,
    note: json['note'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  /// `scam` veya `safe`.
  final String decision;
  final String? note;
  final DateTime createdAt;
}

class CampaignDetail {
  const CampaignDetail({
    required this.id,
    required this.status,
    required this.primaryDomain,
    required this.brandName,
    required this.uniqueReporterCount,
    required this.avgRiskScore,
    required this.lastSeenAt,
    required this.categoryName,
    required this.reportCount,
    required this.firstSeenAt,
    required this.verifiedBy,
    required this.reports,
    required this.reviews,
  });

  factory CampaignDetail.fromJson(Map<String, dynamic> json) => CampaignDetail(
    id: json['id'] as String,
    status: CampaignStatus.fromCode(json['status'] as String?),
    primaryDomain: json['primary_domain'] as String?,
    brandName: (json['brand'] as Map<String, dynamic>?)?['name'] as String?,
    uniqueReporterCount: json['unique_reporter_count'] as int,
    avgRiskScore: double.parse('${json['avg_risk_score']}'),
    lastSeenAt: DateTime.parse(json['last_seen_at'] as String),
    categoryName:
        (json['category'] as Map<String, dynamic>?)?['name'] as String?,
    reportCount: json['report_count'] as int,
    firstSeenAt: DateTime.parse(json['first_seen_at'] as String),
    verifiedBy: json['verified_by'] as String?,
    reports: [
      for (final item in json['reports'] as List<dynamic>? ?? const [])
        CampaignReport.fromJson(item as Map<String, dynamic>),
    ],
    reviews: [
      for (final item in json['analyst_reviews'] as List<dynamic>? ?? const [])
        CampaignReview.fromJson(item as Map<String, dynamic>),
    ],
  );

  final String id;
  final CampaignStatus status;
  final String? primaryDomain;
  final String? brandName;
  final int uniqueReporterCount;
  final double avgRiskScore;
  final DateTime lastSeenAt;
  final String? categoryName;
  final int reportCount;
  final DateTime firstSeenAt;
  final String? verifiedBy;
  final List<CampaignReport> reports;
  final List<CampaignReview> reviews;
}
