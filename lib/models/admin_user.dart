import 'app_role.dart';

class AdminUser {
  const AdminUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.cityName,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
    id: json['id'] as String,
    fullName: json['full_name'] as String,
    email: json['email'] as String,
    cityName: json['city_name'] as String?,
    role: AppRole.fromCode(json['role_code'] as String?),
    isActive: json['is_active'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final String id;
  final String fullName;
  final String email;
  final String? cityName;
  final AppRole? role;
  final bool isActive;
  final DateTime createdAt;
}
