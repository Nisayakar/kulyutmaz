import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/rule_set.dart';

/// Kural setini cihazda saklar. Mesaj veya kullanıcı bilgisi saklamaz.
class RuleSetCache {
  static const _key = 'rule_set_cache';

  Future<RuleSet?> load() async {
    final preferences = await SharedPreferences.getInstance();
    try {
      final json = preferences.getString(_key);
      if (json == null) return null;
      return RuleSet.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      // Bozuk veya eski biçimdeki kayıt yok sayılır.
      await preferences.remove(_key);
      return null;
    }
  }

  Future<void> save(RuleSet ruleSet) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_key, jsonEncode(ruleSet.toJson()));
    } catch (error) {
      // Saklanamazsa kurallar bir sonraki açılışta yeniden indirilir.
      debugPrint('Kural seti saklanamadı: $error');
    }
  }
}
