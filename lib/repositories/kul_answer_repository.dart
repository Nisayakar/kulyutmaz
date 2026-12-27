import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/database_error_mapper.dart';
import '../models/kul_answer.dart';
import '../models/kul_answer_input.dart';

const _table = 'kul_answers';
const _select =
    'id, title, category, mood, action, roles, sort_order, examples, '
    'keywords, answer, is_active';

class KulAnswerRepository {
  const KulAnswerRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw mapDatabaseError(error);
    }
  }

  /// Satır dönmediyse kayıt yoktur veya yazma yetkisi yoktur.
  void _requireRows(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) throw const AppException(AppStrings.notFound);
  }

  /// Rol süzmesini RLS yapar.
  Future<List<KulAnswer>> fetchActive() => _guard(() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .eq('is_active', true)
        .order('sort_order', ascending: true)
        .order('id', ascending: true);
    return KulAnswer.listFromJson(rows);
  });

  Future<List<KulAnswer>> fetchAll() => _guard(() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .order('sort_order', ascending: true)
        .order('id', ascending: true);
    return KulAnswer.listFromJson(rows);
  });

  Future<KulAnswer?> fetchById(int id) => _guard(() async {
    final row = await _client
        .from(_table)
        .select(_select)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : KulAnswer.listFromJson([row]).firstOrNull;
  });

  Future<void> save(KulAnswerInput input, {int? id}) => _guard(() async {
    if (id == null) {
      await _client.from(_table).insert(input.toJson());
      return;
    }
    _requireRows(
      await _client
          .from(_table)
          .update(input.toJson())
          .eq('id', id)
          .select('id'),
    );
  });

  Future<void> delete(int id) => _guard(() async {
    _requireRows(await _client.from(_table).delete().eq('id', id).select('id'));
  });
}
