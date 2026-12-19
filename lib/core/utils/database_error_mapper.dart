import 'dart:io';

import '../constants/app_strings.dart';
import '../errors/app_exception.dart';

AppException mapDatabaseError(Object error) {
  if (error is AppException) return error;
  final text = error.toString();
  if (error is SocketException ||
      text.contains('SocketException') ||
      text.contains('Failed host lookup')) {
    return const AppException(AppStrings.noInternet);
  }
  return const AppException(AppStrings.genericError);
}
