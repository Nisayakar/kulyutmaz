import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/database_error_mapper.dart';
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
    } catch (error) {
      throw mapDatabaseError(error);
    }
  }
}
