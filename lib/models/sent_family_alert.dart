class SentFamilyAlert {
  const SentFamilyAlert({
    required this.id,
    required this.recipientName,
    required this.campaignId,
    required this.brandName,
    required this.note,
    required this.isRead,
    required this.createdAt,
  });

  factory SentFamilyAlert.fromJson(Map<String, dynamic> json) =>
      SentFamilyAlert(
        id: json['id'] as String,
        recipientName: json['recipient_name'] as String?,
        campaignId: json['campaign_id'] as String,
        brandName: json['brand_name'] as String?,
        note: json['note'] as String?,
        isRead: json['is_read'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );

  final String id;
  final String? recipientName;
  final String campaignId;
  final String? brandName;
  final String? note;
  final bool isRead;
  final DateTime createdAt;
}
