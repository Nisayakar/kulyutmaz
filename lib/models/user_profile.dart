class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    this.cityId,
    this.cityName,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final city = json['cities'] as Map<String, dynamic>?;
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      cityId: json['city_id'] as int?,
      cityName: city?['name'] as String?,
    );
  }

  final String id;
  final String fullName;
  final int? cityId;
  final String? cityName;
}
