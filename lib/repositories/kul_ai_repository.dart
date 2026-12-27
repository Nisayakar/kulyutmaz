import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/kul_ai_service.dart';

/// `kul-ask` Edge Function'ı üzerinden yapay zekâya sorar.
class SupabaseKulAi implements KulAi {
  SupabaseKulAi(this._client);

  static const _timeout = Duration(seconds: 15);

  final SupabaseClient _client;

  @override
  Future<KulAiReply> ask({
    required String question,
    required List<KulAiTurn> history,
    bool voice = false,
  }) async {
    try {
      final response = await _client.functions
          .invoke(
            'kul-ask',
            body: {
              'question': question,
              'history': [for (final turn in history) turn.toJson()],
              if (voice) 'mode': 'voice',
            },
          )
          .timeout(_timeout);
      return KulAiReply.fromJson(response.data);
    } catch (error) {
      final failure = kulAiFailureFor(error);
      // Soru, cevap ve oturum bilgisi yazılmaz; yalnızca sebep.
      if (kDebugMode) {
        final status = error is FunctionException ? error.status : null;
        debugPrint('Kül yapay zekâ: ${failure.name} (${status ?? '-'})');
      }
      throw KulAiException(failure);
    }
  }
}
