import 'campaign_status.dart';

class QueueCampaign {
  const QueueCampaign({
    required this.id,
    required this.status,
    required this.primaryDomain,
    required this.brandName,
    required this.uniqueReporterCount,
    required this.avgRiskScore,
    required this.lastSeenAt,
    required this.sampleText,
  });

  factory QueueCampaign.fromJson(Map<String, dynamic> json) {
    final reports = json['reports'] as List<dynamic>? ?? const [];
    return QueueCampaign(
      id: json['id'] as String,
      status: CampaignStatus.fromCode(json['status'] as String?),
      primaryDomain: json['primary_domain'] as String?,
      brandName: (json['brand'] as Map<String, dynamic>?)?['name'] as String?,
      uniqueReporterCount: json['unique_reporter_count'] as int,
      avgRiskScore: double.parse('${json['avg_risk_score']}'),
      lastSeenAt: DateTime.parse(json['last_seen_at'] as String),
      sampleText: reports.isEmpty
          ? null
          : (reports.first as Map<String, dynamic>)['masked_text'] as String?,
    );
  }

  final String id;
  final CampaignStatus status;
  final String? primaryDomain;
  final String? brandName;
  final int uniqueReporterCount;
  final double avgRiskScore;
  final DateTime lastSeenAt;

  /// En son ihbarın maskelenmiş metni.
  final String? sampleText;
}
