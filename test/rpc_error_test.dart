import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/core/utils/rpc_error_mapper.dart';
import 'package:kulyutmaz/repositories/report_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

AppException _map(String code) =>
    mapRpcError(PostgrestException(message: code));

void main() {
  test('özel hata sınıfları', () {
    final reported = _map('already_reported');
    expect(reported, isA<AlreadyReportedException>());
    expect(reported.message, 'Bu mesajı zaten ihbar ettin.');

    final appealed = _map('already_appealed');
    expect(appealed, isA<AlreadyAppealedException>());
    expect(appealed.message, 'Bu mesaja zaten itiraz ettin.');
  });

  test('sunucu hata kodları', () {
    expect(
      _map('already_resolved').message,
      'Bu itiraz başka bir analist tarafından sonuçlandırılmış.',
    );
    expect(
      _map('rate_limited').message,
      'Bugün çok fazla istek gönderdin. Yarın tekrar dene.',
    );
    expect(_map('not_allowed').message, 'Bu işlem için yetkin yok.');
    expect(_map('not_found').message, 'Kayıt bulunamadı.');
    for (final code in ['invalid_input', 'invalid_fingerprint', 'başka']) {
      expect(_map(code).message, AppStrings.genericError);
    }
  });

  test('sıradan hatalar AppException olur', () {
    expect(_map('already_resolved'), isNot(isA<AlreadyAppealedException>()));
    expect(_map('not_found'), isNot(isA<AlreadyReportedException>()));
  });

  test('internet yok', () {
    expect(
      mapRpcError(const SocketException('x')).message,
      AppStrings.noInternet,
    );
  });

  test('AppException aynen döner', () {
    const error = AppException('x');
    expect(mapRpcError(error), same(error));
  });

  test('mapReportError ile mapRpcError aynı sonucu verir', () {
    for (final code in [
      'already_reported',
      'already_appealed',
      'already_resolved',
      'rate_limited',
      'not_allowed',
      'not_found',
      'invalid_input',
    ]) {
      final error = PostgrestException(message: code);
      expect(mapReportError(error).message, mapRpcError(error).message);
      expect(mapReportError(error).runtimeType, mapRpcError(error).runtimeType);
    }
  });
}
