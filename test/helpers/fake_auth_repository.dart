import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/models/user_profile.dart';
import 'package:kulyutmaz/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Oturumu `u1` kullanıcısıyla açık; hata alanları doluysa çağrılar başarısız,
/// gecikme alanları doluysa okumalar o kadar sürer.
class FakeAuthRepository extends Fake implements AuthRepository {
  Object? roleError;
  Object? profileError;
  Object? signOutError;
  Duration? roleDelay;
  Duration? profileDelay;
  void Function()? onSignOut;

  /// Çıkış çağrısı oturumu cihazdan siler mi?
  bool signOutRemovesSession = true;
  bool _signedIn = true;

  static const _user = User(
    id: 'u1',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );

  @override
  User? get currentUser => _signedIn ? _user : null;
  RoleState roleState = const RoleState(role: AppRole.user, isActive: true);
  int roleReads = 0;
  int profileReads = 0;

  @override
  Stream<AuthState> authStateChanges() => Stream.value(
    AuthState(
      AuthChangeEvent.initialSession,
      Session(accessToken: 'token', tokenType: 'bearer', user: _user),
    ),
  );

  @override
  Future<RoleState> fetchRoleState() async {
    roleReads++;
    final delay = roleDelay;
    if (delay != null) await Future<void>.delayed(delay);
    final error = roleError;
    if (error != null) throw error;
    return roleState;
  }

  @override
  Future<UserProfile> fetchProfile() async {
    profileReads++;
    final delay = profileDelay;
    if (delay != null) await Future<void>.delayed(delay);
    final error = profileError;
    if (error != null) throw error;
    return const UserProfile(id: 'u1', fullName: 'Elif Kaya');
  }

  @override
  Future<void> signOut() async {
    onSignOut?.call();
    if (signOutRemovesSession) _signedIn = false;
    final error = signOutError;
    if (error != null) throw error;
  }
}
