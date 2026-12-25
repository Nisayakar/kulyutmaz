class ReceivedFamilyAlert {
  const ReceivedFamilyAlert({
    required this.id,
    required this.senderName,
    required this.campaignId,
    required this.brandName,
    required this.categoryName,
    required this.note,
    required this.isRead,
    required this.campaignVerified,
    required this.createdAt,
  });

  factory ReceivedFamilyAlert.fromJson(Map<String, dynamic> json) =>
      ReceivedFamilyAlert(
        id: json['id'] as String,
        senderName: json['sender_name'] as String?,
        campaignId: json['campaign_id'] as String,
        brandName: json['brand_name'] as String?,
        categoryName: json['category_name'] as String?,
        note: json['note'] as String?,
        isRead: json['is_read'] as bool? ?? false,
        campaignVerified: json['campaign_verified'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );

  final String id;
  final String? senderName;
  final String campaignId;
  final String? brandName;
  final String? categoryName;
  final String? note;
  final bool isRead;
  final bool campaignVerified;
  final DateTime createdAt;
}
