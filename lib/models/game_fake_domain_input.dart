/// Admin'in kaydettiği sahte adres alanları.
class GameFakeDomainInput {
  const GameFakeDomainInput({
    required this.domain,
    required this.trick,
    required this.reason,
    required this.brandId,
    required this.isActive,
  });

  final String domain;
  final String trick;
  final String reason;
  final int? brandId;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'domain': domain.trim().toLowerCase(),
    'trick': trick.trim(),
    'reason': reason.trim(),
    'brand_id': brandId,
    'is_active': isActive,
  };
}
