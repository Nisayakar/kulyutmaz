import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/kul_answer.dart';

/// Son indirilen Kül cevaplarını cihazda saklar. Soru veya yazışma saklamaz.
class KulAnswerCache {
  static const _key = 'kul_answers_cache';

  Future<List<KulAnswer>?> load() async {
    final preferences = await SharedPreferences.getInstance();
    try {
      final json = preferences.getString(_key);
      if (json == null) return null;
      return KulAnswer.listFromJson(jsonDecode(json) as List<dynamic>);
    } catch (_) {
      // Bozuk veya eski biçimdeki kayıt yok sayılır.
      await preferences.remove(_key);
      return null;
    }
  }

  Future<void> save(List<KulAnswer> answers) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _key,
        jsonEncode([for (final answer in answers) answer.toJson()]),
      );
    } catch (error) {
      // Saklanamazsa cevaplar bir sonraki açılışta yeniden indirilir.
      debugPrint('Kül cevapları saklanamadı: $error');
    }
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
