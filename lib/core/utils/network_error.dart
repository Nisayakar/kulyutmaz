import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_strings.dart';
import '../errors/app_exception.dart';

/// Hata internet bağlantısı olmadığı için mi oluştu?
bool isNetworkError(Object error) {
  if (error is AppException) return error.message == AppStrings.noInternet;
  if (error is SocketException ||
      error is TimeoutException ||
      error is AuthRetryableFetchException) {
    return true;
  }
  final text = error.toString();
  return text.contains('SocketException') ||
      text.contains('Failed host lookup') ||
      text.contains('ClientException');
}
