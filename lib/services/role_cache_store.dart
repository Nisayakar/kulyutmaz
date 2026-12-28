import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_role.dart';
import '../models/role_state.dart';

/// Son okunan rolü internetsiz açılış için cihazda saklar.
///
/// Hatalar yutulur: kayıt okunamazsa uygulama rolü yalnızca sunucudan alır.
class RoleCacheStore {
  static const _userIdKey = 'role_cache_user_id';
  static const _codeKey = 'role_cache_code';
  static const _activeKey = 'role_cache_active';

  Future<void> save(String userId, RoleState state) async {
    final role = state.role;
    if (role == null) return clear();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_userIdKey, userId);
      await preferences.setString(_codeKey, role.code);
      await preferences.setBool(_activeKey, state.isActive);
    } catch (_) {
      // Kayıt yazılamazsa okunan rol yine kullanılır.
    }
  }

  Future<RoleState?> load(String userId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (preferences.getString(_userIdKey) != userId) return null;
      final role = AppRole.fromCode(preferences.getString(_codeKey));
      final isActive = preferences.getBool(_activeKey);
      if (role == null || isActive == null) return null;
      return RoleState(role: role, isActive: isActive);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_userIdKey);
      await preferences.remove(_codeKey);
      await preferences.remove(_activeKey);
    } catch (_) {
      // Kayıt başka kullanıcıya verilmez; kimlik eşleşmesi aranır.
    }
  }
}
