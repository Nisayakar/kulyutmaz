import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/health_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(supabaseClientProvider)),
);

// Riverpod'un otomatik yeniden denemesi kapalı: hata hemen gösterilir,
// yeniden deneme "Tekrar dene" butonuyla yapılır.
final connectionCheckProvider = FutureProvider<void>(
  (ref) => ref.watch(healthRepositoryProvider).checkConnection(),
  retry: (retryCount, error) => null,
);
