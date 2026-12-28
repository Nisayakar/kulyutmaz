import 'package:shared_preferences/shared_preferences.dart';

/// Bu telefonda bildirim gösterilecek hesabı ve kaydedilen token'ı saklar.
///
/// Hatalar yutulur: okunamayan kayıt yok sayılır.
class PushStore {
  static const _userIdKey = 'push_user_id';
  static const _tokenKey = 'push_token';

  Future<String?> userId() => _read(_userIdKey);

  Future<void> setUserId(String id) => _write(_userIdKey, id);

  Future<String?> token() => _read(_tokenKey);

  Future<void> setToken(String token) => _write(_tokenKey, token);

  Future<void> clear() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_userIdKey);
      await preferences.remove(_tokenKey);
    } catch (_) {
      // Silinemeyen kayıt bir sonraki girişte üzerine yazılır.
    }
  }

  Future<String?> _read(String key) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      // Arka plandaki işlem ön plandaki değişikliği görmelidir.
      await preferences.reload();
      return preferences.getString(key);
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(key, value);
    } catch (_) {
      // Yazılamazsa bir sonraki kayıtta yeniden denenir.
    }
  }
}
