import '../core/errors/app_exception.dart';
import '../models/analysis_record.dart';
import '../repositories/appeal_repository.dart';
import 'analysis_history_store.dart';
import 'appeal_params.dart';

class AppealService {
  const AppealService(this._repository, this._store);

  final AppealRepository _repository;
  final AnalysisHistoryStore _store;

  Future<void> submit(AnalysisRecord record, String reason) async {
    try {
      await _repository.submit(buildAppealParams(record, reason));
      await _markAppealed(record.id);
    } on AlreadyAppealedException {
      await _markAppealed(record.id);
      rethrow;
    }
  }

  Future<void> _markAppealed(String id) async {
    try {
      await _store.markAppealed(id, DateTime.now());
    } catch (_) {
      // İtiraz sunucuda kayıtlıdır; cihazdaki işaretin yazılamaması yok sayılır.
    }
  }
}
