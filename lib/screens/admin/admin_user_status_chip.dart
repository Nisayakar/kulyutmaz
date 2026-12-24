import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../models/app_role.dart';
import '../../models/risk_level.dart';
import '../../widgets/status_chip.dart';

/// Hesap askıdaysa "Askıda", değilse rol etiketi.
class AdminUserStatusChip extends StatelessWidget {
  const AdminUserStatusChip({
    super.key,
    required this.role,
    required this.isActive,
  });

  final AppRole? role;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    if (!isActive) {
      return const StatusChip(
        label: AppStrings.adminUserSuspendedChip,
        tone: RiskLevel.high,
      );
    }
    return StatusChip(
      label: role?.label ?? AppStrings.adminUnknownRole,
      tone: switch (role) {
        AppRole.admin => RiskLevel.high,
        AppRole.analyst => RiskLevel.medium,
        _ => RiskLevel.low,
      },
    );
  }
}
