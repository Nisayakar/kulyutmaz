import '../../models/role_state.dart';

const _guestPaths = {'/login', '/register', '/forgot-password'};

String? resolveRedirect({
  required String location,
  required bool isLoggedIn,
  required bool isRoleLoading,
  required RoleState? roleState,
  required bool isResettingPassword,
}) {
  if (isResettingPassword && location == '/forgot-password') return null;

  if (!isLoggedIn) {
    return _guestPaths.contains(location) ? null : '/login';
  }

  final state = roleState;
  if (isRoleLoading || state == null) {
    return location == '/' ? null : '/';
  }

  final role = state.role;
  if (role == null || state.isSuspended) {
    return location == '/suspended' ? null : '/suspended';
  }

  final home = role.homePath;
  if (location == '/' ||
      location == '/suspended' ||
      _guestPaths.contains(location)) {
    return home;
  }
  if (location == home || location.startsWith('$home/')) return null;
  return home;
}
