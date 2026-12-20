import '../core/errors/app_exception.dart';
import '../models/analysis_record.dart';
import '../models/report_outcome.dart';
import '../repositories/report_repository.dart';
import 'analysis_history_store.dart';
import 'report_draft.dart';

class ReportService {
  const ReportService(this._repository, this._store);

  final ReportRepository _repository;
  final AnalysisHistoryStore _store;

  Future<ReportOutcome> submit(AnalysisRecord record) async {
    final draft = buildReportDraft(record);
    try {
      final outcome = await _repository.submit(draft.params);
      await _markReported(record.id);
      return outcome;
    } on AlreadyReportedException {
      await _markReported(record.id);
      rethrow;
    }
  }

  Future<void> _markReported(String id) async {
    try {
      await _store.markReported(id, DateTime.now());
    } catch (_) {
      // İhbar sunucuda kayıtlıdır; cihazdaki işaretin yazılamaması yok sayılır.
    }
  }
}
