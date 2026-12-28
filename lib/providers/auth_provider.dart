import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/network_error.dart';
import '../models/role_state.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import '../services/role_cache_store.dart';
import 'analysis_provider.dart';
import 'game_provider.dart';
import 'kul_provider.dart';
import 'push_provider.dart';
import 'settings_provider.dart';
import 'sms_protection_provider.dart';
import 'supabase_provider.dart';

/// Cihazda gösterilecek bir şey varken sunucu en fazla bu kadar beklenir.
const _readTimeout = Duration(seconds: 3);

/// Çıkış, push sunucularını en fazla bu kadar bekler.
const _pushTimeout = Duration(seconds: 3);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final roleCacheStoreProvider = Provider<RoleCacheStore>(
  (ref) => RoleCacheStore(),
);

/// İnternet hataları akıştan ayıklanır: süresi dolmuş oturum anahtarı
/// internetsiz yenilenemese de son oturum bilgisi korunur.
final authStateProvider = StreamProvider<AuthState>(
  (ref) => ref
      .watch(authRepositoryProvider)
      .authStateChanges()
      .handleError(
        (Object _) {},
        test: (error) => isNetworkError(error as Object),
      ),
  retry: (retryCount, error) => null,
);

/// İnternet yokken aynı kullanıcının cihazda kayıtlı rolü döner.
final roleStateProvider = FutureProvider<RoleState?>((ref) async {
  final authState = await ref.watch(authStateProvider.future);
  final session = authState.session;
  if (session == null) return null;
  final userId = session.user.id;
  final repository = ref.read(authRepositoryProvider);
  final cache = ref.read(roleCacheStoreProvider);
  final cached = await cache.load(userId);
  try {
    // Kayıt yoksa gösterilecek başka rol olmadığı için sınırsız beklenir.
    final request = repository.fetchRoleState();
    final roleState = await (cached == null
        ? request
        : request.timeout(_readTimeout));
    // Bu okuma sürerken çıkış yapıldıysa kayıt yeniden yazılmaz.
    if (ref.mounted) await cache.save(userId, roleState);
    return roleState;
  } catch (error) {
    if (!isNetworkError(error) || cached == null || !ref.mounted) rethrow;
    _refreshLater(ref);
    return cached;
  }
}, retry: (retryCount, error) => null);

final currentProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authState = await ref.watch(authStateProvider.future);
  if (authState.session == null) return null;
  try {
    return await ref
        .read(authRepositoryProvider)
        .fetchProfile()
        .timeout(_readTimeout);
  } catch (error) {
    if (isNetworkError(error) && ref.mounted) _refreshLater(ref);
    rethrow;
  }
}, retry: (retryCount, error) => null);

/// İnternet gelmiş olabilir diye provider'ı bir süre sonra yeniden çalıştırır.
void _refreshLater(Ref ref) {
  final timer = Timer(const Duration(seconds: 30), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
}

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

  /// İnternet yokken de oturum cihazdan silinir; sunucuya haber verilememesi
  /// çıkışı başarısız saydırmaz.
  Future<bool> signOut() async {
    state = const AsyncLoading();
    await _unregisterPushToken();
    var ok = await _run(_repository.signOut);
    if (_repository.currentUser != null) return ok;
    if (!ok && isNetworkError(state.error!)) {
      state = const AsyncData(null);
      ok = true;
    }
    await _clearDeviceData();
    return ok;
  }

  /// Oturum kapanmadan yapılmalıdır. Başarısız olursa da çıkış sürer.
  Future<void> _unregisterPushToken() async {
    try {
      final token = await ref.read(pushStoreProvider).token();
      if (token == null) return;
      await ref
          .read(pushRepositoryProvider)
          .unregister(token)
          .timeout(_pushTimeout);
    } catch (_) {
      // Token silinemese de telefonda eski hesabın bildirimi gösterilmez.
    }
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
      await ref.read(gameFakesCacheProvider).clear();
    } catch (_) {
      // Temizlik hatası çıkışın sonucunu değiştirmez.
    }
    try {
      await ref.read(gameScoreStoreProvider).clear();
    } catch (_) {
      // Temizlik hatası çıkışın sonucunu değiştirmez.
    }
    try {
      await ref.read(appSettingsStoreProvider).clearKulBuddyPosition();
    } catch (_) {
      // Temizlik hatası çıkışın sonucunu değiştirmez.
    }
    await ref.read(roleCacheStoreProvider).clear();
    await ref.read(pushStoreProvider).clear();
    try {
      await ref.read(pushServiceProvider)?.deleteToken().timeout(_pushTimeout);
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
