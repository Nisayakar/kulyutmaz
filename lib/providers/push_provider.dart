import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/push_repository.dart';
import '../services/push_service.dart';
import '../services/push_store.dart';
import 'supabase_provider.dart';

/// Firebase başlatılabildiyse `main.dart` değiştirir; null iken push kapalıdır.
final pushServiceProvider = Provider<PushService?>((ref) => null);

final pushStoreProvider = Provider<PushStore>((ref) => PushStore());

final pushRepositoryProvider = Provider<PushRepository>(
  (ref) => PushRepository(ref.watch(supabaseClientProvider)),
);
