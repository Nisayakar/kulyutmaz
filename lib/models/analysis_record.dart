import 'analysis_result.dart';
import 'analysis_source.dart';

class AnalysisRecord {
  const AnalysisRecord({
    required this.id,
    required this.analyzedAt,
    required this.source,
    required this.text,
    required this.result,
    this.reportedAt,
    this.appealedAt,
  });

  factory AnalysisRecord.fromJson(Map<String, dynamic> json) => AnalysisRecord(
    id: json['id'] as String,
    analyzedAt: DateTime.parse(json['analyzed_at'] as String),
    source: AnalysisSource.fromCode(json['source'] as String),
    text: json['text'] as String,
    result: AnalysisResult.fromJson(json['result'] as Map<String, dynamic>),
    reportedAt: DateTime.tryParse(json['reported_at'] as String? ?? ''),
    appealedAt: DateTime.tryParse(json['appealed_at'] as String? ?? ''),
  );

  final String id;
  final DateTime analyzedAt;
  final AnalysisSource source;
  final String text;
  final AnalysisResult result;
  final DateTime? reportedAt;
  final DateTime? appealedAt;

  AnalysisRecord withReportedAt(DateTime at) => AnalysisRecord(
    id: id,
    analyzedAt: analyzedAt,
    source: source,
    text: text,
    result: result,
    reportedAt: at,
    appealedAt: appealedAt,
  );

  AnalysisRecord withAppealedAt(DateTime at) => AnalysisRecord(
    id: id,
    analyzedAt: analyzedAt,
    source: source,
    text: text,
    result: result,
    reportedAt: reportedAt,
    appealedAt: at,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'analyzed_at': analyzedAt.toIso8601String(),
    'source': source.code,
    'text': text,
    'result': result.toJson(),
    if (reportedAt != null) 'reported_at': reportedAt!.toIso8601String(),
    if (appealedAt != null) 'appealed_at': appealedAt!.toIso8601String(),
  };
}
