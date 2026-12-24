import 'suggestion_status.dart';

class AdminSuggestion {
  const AdminSuggestion({
    required this.id,
    required this.domain,
    required this.brandId,
    required this.brandName,
    required this.suggestedByName,
    required this.status,
    required this.createdAt,
    required this.reviewedAt,
  });

  factory AdminSuggestion.fromJson(Map<String, dynamic> json) =>
      AdminSuggestion(
        id: json['id'] as String,
        domain: json['domain'] as String,
        brandId: json['brand_id'] as int?,
        brandName: (json['brand'] as Map<String, dynamic>?)?['name'] as String?,
        suggestedByName:
            (json['suggester'] as Map<String, dynamic>?)?['full_name']
                as String?,
        status: SuggestionStatus.fromCode(json['status'] as String?),
        createdAt: DateTime.parse(json['created_at'] as String),
        reviewedAt: DateTime.tryParse(json['reviewed_at'] as String? ?? ''),
      );

  final String id;
  final String domain;
  final int? brandId;
  final String? brandName;
  final String? suggestedByName;
  final SuggestionStatus status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
}
