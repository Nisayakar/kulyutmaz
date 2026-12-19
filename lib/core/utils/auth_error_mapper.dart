import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_strings.dart';

String mapAuthError(Object error) {
  if (error is SocketException || error is AuthRetryableFetchException) {
    return AppStrings.noInternet;
  }
  if (error is AuthException) {
    switch (error.code) {
      case 'invalid_credentials':
        return 'E-posta veya şifre hatalı.';
      case 'user_already_exists':
      case 'email_exists':
        return 'Bu e-posta adresiyle zaten bir hesap var.';
      case 'weak_password':
        return 'Şifre yeterince güçlü değil.';
      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return 'Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar dene.';
      case 'otp_expired':
      case 'invalid_otp':
        return 'Kod hatalı veya süresi dolmuş.';
      case 'email_not_confirmed':
        return 'E-posta adresin henüz doğrulanmadı.';
    }
  }
  return AppStrings.genericError;
}
