import 'risk_level.dart';

class FeedRule {
  const FeedRule({
    required this.name,
    required this.description,
    required this.points,
  });

  factory FeedRule.fromJson(Map<String, dynamic> json) => FeedRule(
    name: json['name'] as String,
    description: json['description'] as String,
    points: json['points'] as int,
  );

  final String name;
  final String description;
  final int points;
}

class FeedCampaignDetail {
  const FeedCampaignDetail({
    required this.id,
    required this.primaryDomain,
    required this.brandName,
    required this.categoryId,
    required this.categoryName,
    required this.verifiedBy,
    required this.uniqueReporterCount,
    required this.avgRiskScore,
    required this.lastSeenAt,
    required this.verifiedAt,
    required this.sampleText,
    required this.reportCount,
    required this.firstSeenAt,
    required this.rules,
    required this.officialDomains,
  });

  factory FeedCampaignDetail.fromJson(Map<String, dynamic> json) {
    final rules = [
      for (final item in json['rules'] as List<dynamic>? ?? const [])
        FeedRule.fromJson(item as Map<String, dynamic>),
    ]..sort((a, b) => b.points.compareTo(a.points));

    return FeedCampaignDetail(
      id: json['id'] as String,
      primaryDomain: json['primary_domain'] as String?,
      brandName: json['brand_name'] as String?,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      verifiedBy: json['verified_by'] as String?,
      uniqueReporterCount: json['unique_reporter_count'] as int,
      avgRiskScore: double.parse('${json['avg_risk_score']}'),
      lastSeenAt: DateTime.parse(json['last_seen_at'] as String),
      verifiedAt: DateTime.tryParse(json['verified_at'] as String? ?? ''),
      sampleText: json['sample_text'] as String?,
      reportCount: json['report_count'] as int,
      firstSeenAt: DateTime.parse(json['first_seen_at'] as String),
      rules: rules,
      officialDomains: [
        for (final domain
            in json['official_domains'] as List<dynamic>? ?? const [])
          domain as String,
      ],
    );
  }

  final String id;
  final String? primaryDomain;
  final String? brandName;
  final int? categoryId;
  final String? categoryName;
  final String? verifiedBy;
  final int uniqueReporterCount;
  final double avgRiskScore;
  final DateTime lastSeenAt;
  final DateTime? verifiedAt;
  final String? sampleText;
  final int reportCount;
  final DateTime firstSeenAt;
  final List<FeedRule> rules;
  final List<String> officialDomains;

  int get score => avgRiskScore.round();

  RiskLevel get level => RiskLevel.fromScore(score);
}
