import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/analysis_constants.dart';
import '../models/analysis_record.dart';

/// Yeni kaydı başa ekler; en eski kayıtlar sınırın dışında kalır.
List<AnalysisRecord> addToHistory(
  List<AnalysisRecord> current,
  AnalysisRecord record,
) => [record, ...current].take(maxHistoryEntries).toList();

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

  Future<void> add(AnalysisRecord record) async {
    final records = addToHistory(await loadAll(), record);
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
