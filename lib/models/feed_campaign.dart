import 'risk_level.dart';

class FeedCampaign {
  const FeedCampaign({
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
  });

  factory FeedCampaign.fromJson(Map<String, dynamic> json) => FeedCampaign(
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
  );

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

  /// Kampanyanın en son ihbarının maskelenmiş metni.
  final String? sampleText;

  int get score => avgRiskScore.round();

  RiskLevel get level => RiskLevel.fromScore(score);
}
