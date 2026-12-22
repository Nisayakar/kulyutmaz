import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/rpc_error_mapper.dart';
import '../models/my_appeal.dart';

class AppealRepository {
  const AppealRepository(this._client);

  final SupabaseClient _client;

  /// İtirazı gönderir ve oluşan itirazın `id` değerini döndürür.
  Future<String> submit(Map<String, dynamic> params) async {
    try {
      final json = await _client.rpc<Map<String, dynamic>>(
        'submit_appeal',
        params: params,
      );
      return json['appeal_id'] as String;
    } catch (error) {
      throw mapRpcError(error);
    }
  }

  Future<List<MyAppeal>> fetchMyAppeals() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw const AppException(AppStrings.notAllowed);
      final rows = await _client
          .from('appeals')
          .select(
            'id, created_at, masked_text, risk_score, reason, status, '
            'resolution_note, resolved_at',
          )
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(100);
      return [for (final row in rows) MyAppeal.fromJson(row)];
    } catch (error) {
      throw mapRpcError(error);
    }
  }
}
