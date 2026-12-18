import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../repositories/city_repository.dart';
import 'supabase_provider.dart';

final cityRepositoryProvider = Provider<CityRepository>(
  (ref) => CityRepository(ref.watch(supabaseClientProvider)),
);

final citiesProvider = FutureProvider<List<City>>(
  (ref) => ref.watch(cityRepositoryProvider).fetchCities(),
  retry: (retryCount, error) => null,
);
