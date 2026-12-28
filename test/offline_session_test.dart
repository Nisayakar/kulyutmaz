import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';
import 'package:kulyutmaz/providers/auth_provider.dart';
import 'package:kulyutmaz/providers/supabase_provider.dart';
import 'package:kulyutmaz/services/role_cache_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Her isteği internet yokmuş gibi başarısız kılar.
class _OfflineClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      throw const SocketException('Failed host lookup');
}

String _session({required Duration expiresIn}) {
  final expiresAt =
      DateTime.now().add(expiresIn).millisecondsSinceEpoch ~/ 1000;
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value)));
  final token =
      '${encode({'alg': 'HS256'})}.'
      '${encode({'exp': expiresAt, 'sub': 'u1'})}.c2ln';
  return jsonEncode({
    'access_token': token,
    'refresh_token': 'refresh',
    'token_type': 'bearer',
    'user': {
      'id': 'u1',
      'aud': 'authenticated',
      'app_metadata': <String, dynamic>{},
      'user_metadata': <String, dynamic>{},
      'created_at': '2026-01-01T00:00:00Z',
    },
  });
}

SupabaseClient _client() => SupabaseClient(
  'https://example.supabase.co',
  'anon',
  httpClient: _OfflineClient(),
  authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
);

ProviderContainer _container(SupabaseClient client) {
  final container = ProviderContainer(
    overrides: [supabaseClientProvider.overrideWithValue(client)],
  );
  addTearDown(() async {
    container.dispose();
    await client.dispose();
  });
  container.listen(authStateProvider, (_, _) {}, onError: (_, _) {});
  container.listen(roleStateProvider, (_, _) {}, onError: (_, _) {});
  return container;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await RoleCacheStore().save(
      'u1',
      const RoleState(role: AppRole.analyst, isActive: true),
    );
  });

  for (final (name, expiresIn) in [
    ('geçerli', const Duration(hours: 1)),
    ('süresi dolmuş', const Duration(hours: -2)),
  ]) {
    test(
      'internetsiz açılış, $name anahtar: kayıtlı rol döner',
      () async {
        final client = _client();
        final session = _session(expiresIn: expiresIn);
        // supabase_flutter ile aynı sıra: önce oturum yüklenir, sonra onarılır.
        await client.auth.setInitialSession(session);
        final recovery = client.auth
            .recoverSession(session)
            .then<Object?>((_) => null, onError: (Object error) => error);
        final container = _container(client);

        final state = await container.read(roleStateProvider.future);
        final recoveryError = await recovery;
        await pumpEventQueue();

        expect(
          recoveryError,
          expiresIn.isNegative ? isA<AuthRetryableFetchException>() : isNull,
        );
        expect(state?.role, AppRole.analyst);
        expect(container.read(authStateProvider).hasError, isFalse);
        expect(container.read(roleStateProvider).value?.role, AppRole.analyst);
        expect(client.auth.currentUser?.id, 'u1');
      },
      timeout: const Timeout(Duration(minutes: 1)),
    );
  }

  for (final (name, expiresIn) in [
    ('geçerli', const Duration(hours: 1)),
    ('süresi dolmuş', const Duration(hours: -2)),
  ]) {
    test(
      'internetsiz çıkış, $name anahtar: veriler silinir',
      () async {
        final client = _client();
        await client.auth.setInitialSession(_session(expiresIn: expiresIn));
        final container = _container(client);

        final ok = await container
            .read(authControllerProvider.notifier)
            .signOut();

        expect(ok, isTrue);
        expect(container.read(authControllerProvider).hasError, isFalse);
        expect(client.auth.currentUser, isNull);
        expect(await RoleCacheStore().load('u1'), isNull);
      },
      timeout: const Timeout(Duration(minutes: 1)),
    );
  }

  test('internet dışı oturum hatası akışta kalır', () async {
    final client = _client();
    await client.auth.setInitialSession(
      _session(expiresIn: const Duration(hours: 1)),
    );
    final container = _container(client);
    await container.read(authStateProvider.future);

    // ignore: invalid_use_of_internal_member
    client.auth.notifyException(const AuthException('geçersiz'));
    await pumpEventQueue();

    expect(container.read(authStateProvider).error, isA<AuthException>());
  });
}
