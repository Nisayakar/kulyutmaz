import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/repositories/report_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String _message(String code) =>
    mapReportError(PostgrestException(message: code)).message;

void main() {
  test('already_reported', () {
    final error = mapReportError(
      const PostgrestException(message: 'already_reported'),
    );
    expect(error, isA<AlreadyReportedException>());
    expect(error.message, 'Bu mesajı zaten ihbar ettin.');
  });

  test('sunucu hata kodları', () {
    expect(
      _message('rate_limited'),
      'Bugün çok fazla ihbar gönderdin. Yarın tekrar dene.',
    );
    expect(_message('not_allowed'), 'Bu işlem için yetkin yok.');
    expect(_message('invalid_fingerprint'), AppStrings.genericError);
  });

  test('internet yok', () {
    expect(
      mapReportError(const SocketException('x')).message,
      AppStrings.noInternet,
    );
  });

  test('AppException aynen döner', () {
    const error = AppException('x');
    expect(mapReportError(error), same(error));
  });
}
