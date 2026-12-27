import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/kul_answer.dart';
import 'package:kulyutmaz/services/kul_ai_service.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('hatalar Kül davranışına eşlenir', () {
    expect(
      kulAiFailureFor(const FunctionException(status: 429)),
      KulAiFailure.quota,
    );
    expect(kulAiFailureFor(const SocketException('yok')), KulAiFailure.offline);
    expect(kulAiFailureFor(TimeoutException('geç')), KulAiFailure.offline);
    // İstek gönderilemediğinde asıl hata `details` içindedir.
    expect(
      kulAiFailureFor(
        const FunctionException(
          status: 0,
          details: SocketException('Failed host lookup'),
        ),
      ),
      KulAiFailure.offline,
    );
    expect(
      kulAiFailureFor(
        const FunctionException(
          status: 0,
          details: 'ClientException: Connection closed',
        ),
      ),
      KulAiFailure.offline,
    );
    expect(
      kulAiFailureFor(const FunctionException(status: 500)),
      KulAiFailure.unavailable,
    );
    expect(kulAiFailureFor(const FormatException()), KulAiFailure.unavailable);
  });

  test('cevap okunur, bilinmeyen eylem kodu yok sayılır', () {
    final reply = KulAiReply.fromJson({
      'answer': 'Bankanı ara.',
      'action': 'join_family',
      'remaining': 12,
    });
    expect(reply.answer, 'Bankanı ara.');
    expect(reply.action, KulAction.joinFamily);
    expect(reply.remaining, 12);

    expect(
      KulAiReply.fromJson({
        'answer': 'a',
        'action': 'delete_all',
        'remaining': 1,
      }).action,
      isNull,
    );
  });

  test('ifade çözülür, bilinmeyen ifade yok sayılır', () {
    KulMood? moodOf(Object? mood) =>
        KulAiReply.fromJson({'answer': 'a', 'mood': mood, 'remaining': 1}).mood;

    expect(moodOf('alarm'), KulMood.alarm);
    expect(moodOf('happy'), KulMood.happy);
    expect(moodOf('kızgın'), isNull);
    expect(moodOf(null), isNull);
  });

  test('boş veya bozuk cevap hatadır', () {
    for (final body in [
      {'answer': '  ', 'remaining': 1},
      {'answer': 'a'},
      'metin',
      null,
    ]) {
      expect(() => KulAiReply.fromJson(body), throwsFormatException);
    }
  });
}
