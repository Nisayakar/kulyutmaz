import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/message_text.dart';
import '../models/analysis_record.dart';
import '../models/analysis_source.dart';
import '../models/rule_set.dart';
import 'analysis_history_store.dart';
import 'detection_engine.dart';

/// Elle, paylaşım ve SMS kaynaklarının ortak analiz yolu.
class AnalysisRunner {
  const AnalysisRunner(this._store, this._engine);

  final AnalysisHistoryStore _store;
  final DetectionEngine _engine;

  Future<AnalysisRecord> run({
    required String text,
    required AnalysisSource source,
    required RuleSet ruleSet,
  }) async {
    final prepared = prepareMessageText(text);
    if (prepared.isEmpty) throw const AppException(AppStrings.emptyMessage);
    final result = _engine.analyze(prepared, ruleSet);
    final now = DateTime.now();
    final record = AnalysisRecord(
      id: now.microsecondsSinceEpoch.toString(),
      analyzedAt: now,
      source: source,
      text: prepared,
      result: result,
    );
    await _store.add(record);
    return record;
  }
}
