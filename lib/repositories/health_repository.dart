import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';

class HealthRepository {
  const HealthRepository(this._client);

  final SupabaseClient _client;

  Future<void> checkConnection() async {
    try {
      await _client.from('cities').select('id').limit(1);
    } on SocketException {
      throw const AppException(AppStrings.noInternet);
    } catch (_) {
      throw const AppException(AppStrings.genericError);
    }
  }
}
