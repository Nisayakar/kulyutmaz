class GameFakeDomain {
  const GameFakeDomain({
    required this.id,
    required this.domain,
    required this.trick,
    required this.reason,
    required this.brandId,
    required this.isActive,
  });

  factory GameFakeDomain.fromJson(Map<String, dynamic> json) => GameFakeDomain(
    id: json['id'] as int,
    domain: json['domain'] as String,
    trick: json['trick'] as String,
    reason: json['reason'] as String,
    brandId: json['brand_id'] as int?,
    isActive: json['is_active'] as bool,
  );

  final int id;
  final String domain;
  final String trick;
  final String reason;
  final int? brandId;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'id': id,
    'domain': domain,
    'trick': trick,
    'reason': reason,
    'brand_id': brandId,
    'is_active': isActive,
  };
}
