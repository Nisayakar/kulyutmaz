import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../models/city.dart';

class CityRepository {
  const CityRepository(this._client);

  final SupabaseClient _client;

  Future<List<City>> fetchCities() async {
    try {
      final rows = await _client
          .from('cities')
          .select('id, name')
          .order('name', ascending: true);
      return rows.map(City.fromJson).toList();
    } on SocketException {
      throw const AppException(AppStrings.noInternet);
    } catch (_) {
      throw const AppException(AppStrings.genericError);
    }
  }
}
