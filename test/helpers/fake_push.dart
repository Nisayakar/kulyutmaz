import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/repositories/push_repository.dart';
import 'package:kulyutmaz/services/push_service.dart';
import 'package:kulyutmaz/services/risk_notification_service.dart';

/// Çağrıları `calls` listesine sırayla yazar.
class FakePushRepository extends Fake implements PushRepository {
  FakePushRepository(this.calls);

  final List<String> calls;
  Object? error;

  @override
  Future<void> register(String token) async => _record('register $token');

  @override
  Future<void> unregister(String token) async => _record('unregister $token');

  void _record(String call) {
    calls.add(call);
    final failure = error;
    if (failure != null) throw failure;
  }
}

class FakePushService implements PushService {
  FakePushService(this.calls);

  final List<String> calls;
  final tokens = StreamController<String>.broadcast();
  final messages = StreamController<Map<String, dynamic>>.broadcast();
  Object? deleteError;

  @override
  Future<String?> getToken() async => 'token-1';

  @override
  Stream<String> get onTokenRefresh => tokens.stream;

  @override
  Stream<Map<String, dynamic>> get onForegroundMessage => messages.stream;

  @override
  Future<void> deleteToken() async {
    calls.add('deleteToken');
    final failure = deleteError;
    if (failure != null) throw failure;
  }
}

class FakeNotificationService extends Fake implements RiskNotificationService {
  final shown = <(String, String, String)>[];

  @override
  Future<void> showAccountMessage({
    required String id,
    required String title,
    required String body,
  }) async => shown.add((id, title, body));
}
