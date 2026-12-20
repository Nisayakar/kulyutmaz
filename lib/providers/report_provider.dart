import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/my_report.dart';
import '../repositories/report_repository.dart';
import '../services/report_service.dart';
import 'analysis_provider.dart';
import 'supabase_provider.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(supabaseClientProvider)),
);

final reportServiceProvider = Provider<ReportService>(
  (ref) => ReportService(
    ref.watch(reportRepositoryProvider),
    ref.watch(analysisHistoryStoreProvider),
  ),
);

final myReportsProvider = FutureProvider.autoDispose<List<MyReport>>(
  (ref) => ref.watch(reportRepositoryProvider).fetchMyReports(),
  retry: (retryCount, error) => null,
);
