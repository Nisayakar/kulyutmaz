import 'suggestion_status.dart';

class DomainSuggestion {
  const DomainSuggestion({
    required this.id,
    required this.domain,
    required this.brandName,
    required this.status,
    required this.createdAt,
    required this.reviewedAt,
  });

  factory DomainSuggestion.fromJson(Map<String, dynamic> json) =>
      DomainSuggestion(
        id: json['id'] as String,
        domain: json['domain'] as String,
        brandName: (json['brand'] as Map<String, dynamic>?)?['name'] as String?,
        status: SuggestionStatus.fromCode(json['status'] as String?),
        createdAt: DateTime.parse(json['created_at'] as String),
        reviewedAt: DateTime.tryParse(json['reviewed_at'] as String? ?? ''),
      );

  final String id;
  final String domain;
  final String? brandName;
  final SuggestionStatus status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
}
