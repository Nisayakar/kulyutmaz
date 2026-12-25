class JoinFamilyResult {
  const JoinFamilyResult({required this.ownerName, required this.roleChanged});

  factory JoinFamilyResult.fromJson(Map<String, dynamic> json) =>
      JoinFamilyResult(
        ownerName: json['owner_name'] as String?,
        roleChanged: json['role_changed'] as bool? ?? false,
      );

  final String? ownerName;
  final bool roleChanged;
}
