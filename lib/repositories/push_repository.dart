import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/database_error_mapper.dart';

/// Telefonun FCM token'ını giriş yapan kullanıcıya kaydeder ve siler.
class PushRepository {
  const PushRepository(this._client);

  final SupabaseClient _client;

  Future<void> register(String token) => _call('register_device_token', token);

  Future<void> unregister(String token) =>
      _call('unregister_device_token', token);

  Future<void> _call(String function, String token) async {
    try {
      await _client.rpc<void>(function, params: {'p_token': token});
    } catch (error) {
      throw mapDatabaseError(error);
    }
  }
}
