import 'appeal_status.dart';
import 'risk_level.dart';

class MyAppeal {
  const MyAppeal({
    required this.id,
    required this.createdAt,
    required this.maskedText,
    required this.riskScore,
    required this.riskLevel,
    required this.reason,
    required this.status,
    required this.resolutionNote,
    required this.resolvedAt,
  });

  factory MyAppeal.fromJson(Map<String, dynamic> json) {
    final score = json['risk_score'] as int;
    return MyAppeal(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      maskedText: json['masked_text'] as String,
      riskScore: score,
      riskLevel: RiskLevel.fromScore(score),
      reason: json['reason'] as String,
      status: AppealStatus.fromCode(json['status'] as String?),
      resolutionNote: json['resolution_note'] as String?,
      resolvedAt: DateTime.tryParse(json['resolved_at'] as String? ?? ''),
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
  final DateTime? resolvedAt;
}
