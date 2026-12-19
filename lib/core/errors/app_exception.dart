class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Giriş sırasında hesabın e-postası henüz doğrulanmamışsa fırlatılır.
class EmailNotConfirmedException extends AppException {
  const EmailNotConfirmedException(super.message);
}
