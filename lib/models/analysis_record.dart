import 'analysis_result.dart';
import 'analysis_source.dart';

class AnalysisRecord {
  const AnalysisRecord({
    required this.id,
    required this.analyzedAt,
    required this.source,
    required this.text,
    required this.result,
  });

  factory AnalysisRecord.fromJson(Map<String, dynamic> json) => AnalysisRecord(
    id: json['id'] as String,
    analyzedAt: DateTime.parse(json['analyzed_at'] as String),
    source: AnalysisSource.fromCode(json['source'] as String),
    text: json['text'] as String,
    result: AnalysisResult.fromJson(json['result'] as Map<String, dynamic>),
  );

  final String id;
  final DateTime analyzedAt;
  final AnalysisSource source;
  final String text;
  final AnalysisResult result;

  Map<String, dynamic> toJson() => {
    'id': id,
    'analyzed_at': analyzedAt.toIso8601String(),
    'source': source.code,
    'text': text,
    'result': result.toJson(),
  };
}
