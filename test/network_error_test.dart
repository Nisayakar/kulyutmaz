import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/core/utils/network_error.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('internet hataları tanınır', () {
    for (final error in <Object>[
      const AppException(AppStrings.noInternet),
      const SocketException('kapalı'),
      TimeoutException('süre doldu'),
      AuthRetryableFetchException(),
      Exception('Failed host lookup: example.com'),
    ]) {
      expect(isNetworkError(error), isTrue, reason: '$error');
    }
  });

  test('diğer hatalar internet hatası sayılmaz', () {
    for (final error in <Object>[
      const AppException(AppStrings.genericError),
      const PostgrestException(message: 'yetki yok'),
      const AuthException('oturum yok'),
    ]) {
      expect(isNetworkError(error), isFalse, reason: '$error');
    }
  });
}
