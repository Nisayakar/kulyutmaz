import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/my_appeal.dart';
import '../repositories/appeal_repository.dart';
import '../services/appeal_service.dart';
import 'analysis_provider.dart';
import 'supabase_provider.dart';

final appealRepositoryProvider = Provider<AppealRepository>(
  (ref) => AppealRepository(ref.watch(supabaseClientProvider)),
);

final appealServiceProvider = Provider<AppealService>(
  (ref) => AppealService(
    ref.watch(appealRepositoryProvider),
    ref.watch(analysisHistoryStoreProvider),
  ),
);

final myAppealsProvider = FutureProvider.autoDispose<List<MyAppeal>>(
  (ref) => ref.watch(appealRepositoryProvider).fetchMyAppeals(),
  retry: (retryCount, error) => null,
);
