class FamilyInvite {
  const FamilyInvite({
    required this.id,
    required this.code,
    required this.expiresAt,
    required this.createdAt,
  });

  factory FamilyInvite.fromJson(Map<String, dynamic> json) => FamilyInvite(
    id: json['id'] as String,
    code: json['code'] as String,
    expiresAt: DateTime.parse(json['expires_at'] as String).toLocal(),
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
  );

  final String id;
  final String code;
  final DateTime expiresAt;
  final DateTime createdAt;

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);
}
