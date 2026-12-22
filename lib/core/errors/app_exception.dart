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

/// Kullanıcı aynı kampanyayı daha önce ihbar etmişse fırlatılır.
class AlreadyReportedException extends AppException {
  const AlreadyReportedException(super.message);
}

/// Kullanıcı aynı mesaja zaten açık bir itiraz göndermişse fırlatılır.
class AlreadyAppealedException extends AppException {
  const AlreadyAppealedException(super.message);
}
