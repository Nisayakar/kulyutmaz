import '../models/analysis_record.dart';
import 'report_draft.dart';

/// `submit_appeal` fonksiyonunun parametreleri; metin ihbarla aynı şekilde maskelenir.
Map<String, dynamic> buildAppealParams(AnalysisRecord record, String reason) {
  final params = buildReportDraft(record).params;
  return {
    'p_masked_text': params['p_masked_text'],
    'p_skeleton': params['p_skeleton'],
    'p_fingerprint_hash': params['p_fingerprint_hash'],
    'p_risk_score': record.result.score,
    'p_reason': reason.trim(),
  };
}
