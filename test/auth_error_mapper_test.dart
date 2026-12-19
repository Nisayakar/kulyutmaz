import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/utils/auth_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  String map(String code) => mapAuthError(AuthException('x', code: code));

  test('hata kodları Türkçe mesaja çevrilir', () {
    expect(map('invalid_credentials'), 'E-posta veya şifre hatalı.');
    expect(
      map('user_already_exists'),
      'Bu e-posta adresiyle zaten bir hesap var.',
    );
    expect(map('email_exists'), 'Bu e-posta adresiyle zaten bir hesap var.');
    expect(map('weak_password'), 'Şifre yeterince güçlü değil.');
    const rateLimit =
        'Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar dene.';
    expect(map('over_email_send_rate_limit'), rateLimit);
    expect(map('over_request_rate_limit'), rateLimit);
    expect(map('otp_expired'), 'Kod hatalı veya süresi dolmuş.');
    expect(map('invalid_otp'), 'Kod hatalı veya süresi dolmuş.');
  });

  test('email_not_confirmed kodu Türkçe mesaja çevrilir', () {
    expect(map('email_not_confirmed'), 'E-posta adresin henüz doğrulanmadı.');
  });

  test('SocketException internet yok mesajına çevrilir', () {
    expect(
      mapAuthError(const SocketException('offline')),
      AppStrings.noInternet,
    );
  });

  test('bilinmeyen hata genericError döner', () {
    expect(map('something_else'), AppStrings.genericError);
    expect(mapAuthError(Exception('x')), AppStrings.genericError);
  });
}
