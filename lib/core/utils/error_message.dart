import '../constants/app_strings.dart';
import '../errors/app_exception.dart';

/// Kullanıcıya gösterilebilecek hata metnini döndürür; ham hata metni göstermez.
String errorMessage(Object? error) =>
    error is AppException ? error.message : AppStrings.genericError;
