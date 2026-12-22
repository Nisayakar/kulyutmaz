import '../core/utils/link_extractor.dart';
import 'appeal_status.dart';
import 'campaign_status.dart';
import 'risk_level.dart';

/// Analistin gördüğü itiraz; itiraz edenin kimliğini taşımaz.
class StaffAppeal {
  const StaffAppeal({
    required this.id,
    required this.createdAt,
    required this.maskedText,
    required this.riskScore,
    required this.riskLevel,
    required this.reason,
    required this.status,
    required this.resolutionNote,
    required this.campaignId,
    required this.campaignStatus,
    required this.campaignDomain,
    required this.campaignBrandName,
  });

  factory StaffAppeal.fromJson(Map<String, dynamic> json) {
    final score = json['risk_score'] as int;
    final campaign = json['campaign'] as Map<String, dynamic>?;
    return StaffAppeal(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      maskedText: json['masked_text'] as String,
      riskScore: score,
      riskLevel: RiskLevel.fromScore(score),
      reason: json['reason'] as String,
      status: AppealStatus.fromCode(json['status'] as String?),
      resolutionNote: json['resolution_note'] as String?,
      campaignId: campaign?['id'] as String?,
      campaignStatus: campaign == null
          ? null
          : CampaignStatus.fromCode(campaign['status'] as String?),
      campaignDomain: campaign?['primary_domain'] as String?,
      campaignBrandName:
          (campaign?['brand'] as Map<String, dynamic>?)?['name'] as String?,
    );
  }

  final String id;
  final DateTime createdAt;
  final String maskedText;
  final int riskScore;
  final RiskLevel riskLevel;
  final String reason;
  final AppealStatus status;
  final String? resolutionNote;
  final String? campaignId;
  final CampaignStatus? campaignStatus;
  final String? campaignDomain;
  final String? campaignBrandName;

  /// Güvenilir alan adı önerisi için başlangıç değeri.
  String? get suggestedDomain =>
      campaignDomain ?? extractLinks(maskedText).firstOrNull?.host;
}
