import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/analysis_constants.dart';
import '../models/analysis_record.dart';

/// Yeni kaydı başa ekler; en eski kayıtlar sınırın dışında kalır.
List<AnalysisRecord> addToHistory(
  List<AnalysisRecord> current,
  AnalysisRecord record,
) => [record, ...current].take(maxHistoryEntries).toList();

/// Henüz ihbar edilmemiş eşleşen kaydı ihbar edildi olarak işaretler.
List<AnalysisRecord> markRecordReported(
  List<AnalysisRecord> current,
  String id,
  DateTime at,
) => [
  for (final record in current)
    record.id == id && record.reportedAt == null
        ? record.withReportedAt(at)
        : record,
];

/// Henüz itiraz edilmemiş eşleşen kaydı itiraz edildi olarak işaretler.
List<AnalysisRecord> markRecordAppealed(
  List<AnalysisRecord> current,
  String id,
  DateTime at,
) => [
  for (final record in current)
    record.id == id && record.appealedAt == null
        ? record.withAppealedAt(at)
        : record,
];

/// Analiz geçmişini yalnızca cihazda saklar.
class AnalysisHistoryStore {
  static const _key = 'analysis_history';

  Future<List<AnalysisRecord>> loadAll() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    try {
      final json = preferences.getString(_key);
      if (json == null) return [];
      return [
        for (final item in jsonDecode(json) as List<dynamic>)
          AnalysisRecord.fromJson(item as Map<String, dynamic>),
      ];
    } catch (_) {
      await preferences.remove(_key);
      return [];
    }
  }

  Future<AnalysisRecord?> findById(String id) async =>
      (await loadAll()).where((record) => record.id == id).firstOrNull;

  Future<void> add(AnalysisRecord record) async =>
      _save(addToHistory(await loadAll(), record));

  Future<void> markReported(String id, DateTime at) async =>
      _save(markRecordReported(await loadAll(), id, at));

  Future<void> markAppealed(String id, DateTime at) async =>
      _save(markRecordAppealed(await loadAll(), id, at));

  Future<void> _save(List<AnalysisRecord> records) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode([for (final item in records) item.toJson()]),
    );
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
