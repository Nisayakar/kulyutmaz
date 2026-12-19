import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analysis_record.dart';
import '../services/analysis_history_store.dart';
import '../services/analysis_runner.dart';
import 'rule_set_provider.dart';

final analysisHistoryStoreProvider = Provider<AnalysisHistoryStore>(
  (ref) => AnalysisHistoryStore(),
);

final analysisRunnerProvider = Provider<AnalysisRunner>(
  (ref) => AnalysisRunner(
    ref.watch(analysisHistoryStoreProvider),
    ref.watch(detectionEngineProvider),
  ),
);

final analysisHistoryProvider = FutureProvider<List<AnalysisRecord>>(
  (ref) => ref.watch(analysisHistoryStoreProvider).loadAll(),
  retry: (retryCount, error) => null,
);

final analysisRecordProvider = FutureProvider.autoDispose
    .family<AnalysisRecord?, String>(
      (ref, id) => ref.watch(analysisHistoryStoreProvider).findById(id),
      retry: (retryCount, error) => null,
    );

/// Karşılanmayı bekleyen tek bir değer.
class PendingValueNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String value) => state = value;

  String? take() {
    final value = state;
    state = null;
    return value;
  }
}

final pendingSharedTextProvider =
    NotifierProvider<PendingValueNotifier, String?>(PendingValueNotifier.new);

final pendingResultIdProvider = NotifierProvider<PendingValueNotifier, String?>(
  PendingValueNotifier.new,
);
