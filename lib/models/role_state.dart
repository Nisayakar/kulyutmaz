import 'app_role.dart';

class RoleState {
  const RoleState({required this.role, required this.isActive});

  final AppRole? role;
  final bool isActive;

  bool get isSuspended => !isActive || role == null;
}
