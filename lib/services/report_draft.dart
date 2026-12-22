import '../core/utils/fingerprint.dart';
import '../core/utils/message_text.dart';
import '../core/utils/personal_data_masker.dart';
import '../models/analysis_record.dart';
import '../models/risk_level.dart';

/// Gönderilmeye hazır, maskelenmiş ihbar.
class ReportDraft {
  const ReportDraft({
    required this.maskedText,
    required this.maskCounts,
    required this.params,
  });

  final String maskedText;
  final Map<MaskType, int> maskCounts;

  /// `submit_report` fonksiyonunun parametreleri.
  final Map<String, dynamic> params;

  int get maskedCount => maskCounts.values.fold(0, (sum, count) => sum + count);
}

ReportDraft buildReportDraft(AnalysisRecord record) {
  final mask = maskPersonalData(record.text);
  final maskedText = prepareMessageText(mask.text);
  // Şablon metinden uzun olabilir; sunucunun 2000 karakter sınırı aşılmamalı.
  final skeleton = prepareMessageText(buildSkeleton(maskedText));
  final result = record.result;

  return ReportDraft(
    maskedText: maskedText,
    maskCounts: mask.counts,
    params: {
      'p_masked_text': maskedText,
      'p_skeleton': skeleton,
      'p_fingerprint_hash': fingerprintHash(skeleton),
      'p_primary_domain': result.linkHosts.firstOrNull,
      'p_risk_score': result.score,
      'p_risk_level': result.level.code,
      'p_source': record.source.code,
      'p_brand_id': result.brandId,
      'p_category_id': result.categoryId,
      'p_rule_hits': [
        for (final hit in result.hits)
          {'rule_id': hit.ruleId, 'points': hit.points},
      ],
    },
  );
}

/// Bir mesaj ya ihbar edilir ya da itiraz edilir.
bool _isActionable(AnalysisRecord record) =>
    record.reportedAt == null &&
    record.appealedAt == null &&
    record.result.level != RiskLevel.low;

bool canReport(AnalysisRecord record) => _isActionable(record);

bool canAppeal(AnalysisRecord record) => _isActionable(record);
