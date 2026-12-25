class FamilyPerson {
  const FamilyPerson({
    required this.linkId,
    required this.personId,
    required this.fullName,
    required this.linkedAt,
  });

  factory FamilyPerson.fromJson(Map<String, dynamic> json) => FamilyPerson(
    linkId: json['link_id'] as String,
    personId: json['person_id'] as String,
    fullName: json['full_name'] as String,
    linkedAt: DateTime.parse(json['linked_at'] as String).toLocal(),
  );

  final String linkId;
  final String personId;
  final String fullName;
  final DateTime linkedAt;
}
