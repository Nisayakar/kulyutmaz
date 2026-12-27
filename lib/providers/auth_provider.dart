import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/role_state.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import 'analysis_provider.dart';
import 'kul_provider.dart';
import 'settings_provider.dart';
import 'sms_protection_provider.dart';
import 'supabase_provider.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final authStateProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
  retry: (retryCount, error) => null,
);

final roleStateProvider = FutureProvider<RoleState?>((ref) async {
  final authState = await ref.watch(authStateProvider.future);
  if (authState.session == null) return null;
  return ref.read(authRepositoryProvider).fetchRoleState();
}, retry: (retryCount, error) => null);

final currentProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authState = await ref.watch(authStateProvider.future);
  if (authState.session == null) return null;
  return ref.read(authRepositoryProvider).fetchProfile();
}, retry: (retryCount, error) => null);

class PasswordResetInProgress extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final passwordResetInProgressProvider =
    NotifierProvider<PasswordResetInProgress, bool>(
      PasswordResetInProgress.new,
    );

/// Kayıt işleminin başarılı sonucu.
enum SignUpOutcome { needsVerification, signedIn }

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<bool> signIn({required String email, required String password}) =>
      _run(() => _repository.signIn(email: email, password: password));

  Future<SignUpOutcome?> signUp({
    required String fullName,
    required String email,
    required String password,
    required int cityId,
  }) async {
    var needsVerification = false;
    final ok = await _run(() async {
      needsVerification = await _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
        cityId: cityId,
      );
    });
    if (!ok) return null;
    return needsVerification
        ? SignUpOutcome.needsVerification
        : SignUpOutcome.signedIn;
  }

  Future<bool> verifySignupCode({
    required String email,
    required String code,
  }) => _run(() => _repository.verifySignupCode(email: email, code: code));

  Future<bool> resendSignupCode(String email) =>
      _run(() => _repository.resendSignupCode(email));

  Future<bool> signOut() async {
    final ok = await _run(_repository.signOut);
    if (ok) await _clearDeviceData();
    return ok;
  }

  /// Telefonu başka biri kullanabileceği için cihazdaki veriler silinir.
  Future<void> _clearDeviceData() async {
    try {
      await ref.read(analysisHistoryStoreProvider).clear();
    } catch (_) {
      // Temizlik hatası çıkışın sonucunu değiştirmez.
    }
    try {
      await ref.read(smsSettingsStoreProvider).setEnabled(false);
    } catch (_) {
      // Temizlik hatası çıkışın sonucunu değiştirmez.
    }
    try {
      await ref.read(kulAnswerCacheProvider).clear();
    } catch (_) {
      // Temizlik hatası çıkışın sonucunu değiştirmez.
    }
    try {
      await ref.read(appSettingsStoreProvider).clearKulBuddyPosition();
    } catch (_) {
      // Temizlik hatası çıkışın sonucunu değiştirmez.
    }
    ref.invalidate(analysisHistoryProvider);
    ref.invalidate(smsProtectionProvider);
  }

  Future<bool> sendPasswordResetCode(String email) =>
      _run(() => _repository.sendPasswordResetCode(email));

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final resetting = ref.read(passwordResetInProgressProvider.notifier);
    resetting.set(true);
    try {
      return await _run(
        () => _repository.resetPassword(
          email: email,
          code: code,
          newPassword: newPassword,
        ),
      );
    } finally {
      resetting.set(false);
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    return !state.hasError;
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
