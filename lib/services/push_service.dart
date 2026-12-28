// Token tabanlı metotlar firebase_messaging 17'de kullanımdan kaldırılacak
// olarak işaretli. Yenileri token yerine Firebase Installation ID verir;
// `send-push` token ile gönderdiği için bunlar kullanılır.
// ignore_for_file: deprecated_member_use

import 'package:firebase_messaging/firebase_messaging.dart';

/// Firebase'e ince arayüz; testlerde sahtesi verilir.
abstract class PushService {
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;
  Stream<Map<String, dynamic>> get onForegroundMessage;
  Future<void> deleteToken();
}

class FirebasePushService implements PushService {
  @override
  Future<String?> getToken() => FirebaseMessaging.instance.getToken();

  @override
  Stream<String> get onTokenRefresh =>
      FirebaseMessaging.instance.onTokenRefresh;

  @override
  Stream<Map<String, dynamic>> get onForegroundMessage =>
      FirebaseMessaging.onMessage.map((message) => message.data);

  @override
  Future<void> deleteToken() => FirebaseMessaging.instance.deleteToken();
}
