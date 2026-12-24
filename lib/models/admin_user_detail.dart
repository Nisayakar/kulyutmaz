import 'app_role.dart';

class AdminUserDetail {
  const AdminUserDetail({
    required this.id,
    required this.fullName,
    required this.email,
    required this.cityName,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.assignedAt,
    required this.assignedByName,
    required this.reportCount,
    required this.appealCount,
  });

  factory AdminUserDetail.fromJson(Map<String, dynamic> json) =>
      AdminUserDetail(
        id: json['id'] as String,
        fullName: json['full_name'] as String,
        email: json['email'] as String,
        cityName: json['city_name'] as String?,
        role: AppRole.fromCode(json['role_code'] as String?),
        isActive: json['is_active'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
        assignedAt: DateTime.parse(json['assigned_at'] as String),
        assignedByName: json['assigned_by_name'] as String?,
        reportCount: (json['report_count'] as num).toInt(),
        appealCount: (json['appeal_count'] as num).toInt(),
      );

  final String id;
  final String fullName;
  final String email;
  final String? cityName;
  final AppRole? role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime assignedAt;
  final String? assignedByName;
  final int reportCount;
  final int appealCount;
}
