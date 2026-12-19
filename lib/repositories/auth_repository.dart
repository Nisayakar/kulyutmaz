import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/auth_error_mapper.dart';
import '../models/app_role.dart';
import '../models/role_state.dart';
import '../models/user_profile.dart';

class AuthRepository {
  const AuthRepository(this._client);

  final SupabaseClient _client;

  Stream<AuthState> authStateChanges() => _client.auth.onAuthStateChange;

  User? get currentUser => _client.auth.currentUser;

  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        try {
          await _client.auth.signInWithPassword(
            email: _normalize(email),
            password: password,
          );
        } on AuthException catch (error) {
          if (error.code == 'email_not_confirmed') {
            throw EmailNotConfirmedException(mapAuthError(error));
          }
          rethrow;
        }
      });

  /// Hesap e-posta doğrulaması bekliyorsa `true`, oturum açıldıysa `false`.
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required int cityId,
  }) => _guard(() async {
    final response = await _client.auth.signUp(
      email: _normalize(email),
      password: password,
      data: {'full_name': fullName.trim(), 'city_id': cityId.toString()},
    );
    // Doğrulama açıkken Supabase kayıtlı e-postada hata döndürmez.
    if (response.user?.identities?.isEmpty ?? false) {
      throw const AppException('Bu e-posta adresiyle zaten bir hesap var.');
    }
    return response.session == null;
  });

  Future<void> verifySignupCode({
    required String email,
    required String code,
  }) => _guard(
    () => _client.auth.verifyOTP(
      type: OtpType.signup,
      email: _normalize(email),
      token: code.trim(),
    ),
  );

  Future<void> resendSignupCode(String email) => _guard(
    () => _client.auth.resend(type: OtpType.signup, email: _normalize(email)),
  );

  Future<void> signOut() => _guard(() => _client.auth.signOut());

  Future<void> sendPasswordResetCode(String email) =>
      _guard(() => _client.auth.resetPasswordForEmail(_normalize(email)));

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _guard(() async {
    await _client.auth.verifyOTP(
      type: OtpType.recovery,
      email: _normalize(email),
      token: code.trim(),
    );
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } catch (_) {
      // verifyOTP oturum açtı; şifre değişmeden oturum açık kalmamalı.
      try {
        await _client.auth.signOut();
      } catch (_) {
        // Çıkış hatası yok sayılır; asıl hata aşağıda fırlatılır.
      }
      rethrow;
    }
  });

  Future<RoleState> fetchRoleState() => _guard(() async {
    final row = await _client
        .from('user_roles')
        .select('is_active, roles(code)')
        .eq('user_id', _requireUserId())
        .maybeSingle();
    if (row == null) return const RoleState(role: null, isActive: false);
    final roles = row['roles'] as Map<String, dynamic>?;
    return RoleState(
      role: AppRole.fromCode(roles?['code'] as String?),
      isActive: row['is_active'] as bool,
    );
  });

  Future<UserProfile> fetchProfile() => _guard(() async {
    final row = await _client
        .from('profiles')
        .select('id, full_name, city_id, cities(name)')
        .eq('id', _requireUserId())
        .single();
    return UserProfile.fromJson(row);
  });

  String _requireUserId() {
    final user = currentUser;
    if (user == null) throw const AuthException('Oturum yok.');
    return user.id;
  }

  String _normalize(String email) => email.trim().toLowerCase();

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException(mapAuthError(error));
    }
  }
}
