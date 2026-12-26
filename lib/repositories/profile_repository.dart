import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/auth_error_mapper.dart';
import '../core/utils/rpc_error_mapper.dart';

class ProfileRepository {
  const ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<void> updateProfile({
    required String fullName,
    required int cityId,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw const AppException(AppStrings.notAllowed);
      final rows = await _client
          .from('profiles')
          .update({'full_name': fullName.trim(), 'city_id': cityId})
          .eq('id', userId)
          .select('id');
      if (rows.isEmpty) throw const AppException(AppStrings.notFound);
    } catch (error) {
      throw mapRpcError(error);
    }
  }

  /// Önce mevcut şifre, oturumdaki e-postayla giriş yapılarak doğrulanır.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = _client.auth.currentUser?.email;
    if (email == null) throw const AppException(AppStrings.notAllowed);
    try {
      await _client.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );
    } catch (error) {
      throw AppException(
        mapAuthError(error) == AppStrings.noInternet
            ? AppStrings.noInternet
            : AppStrings.currentPasswordWrong,
      );
    }
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } catch (error) {
      if (error is AuthException && error.code == 'same_password') {
        throw const AppException(AppStrings.samePassword);
      }
      throw AppException(mapAuthError(error));
    }
  }
}
