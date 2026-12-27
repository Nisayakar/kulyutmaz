import 'dart:async';

import 'package:kulyutmaz/services/kul_ai_service.dart';

class FakeKulAi implements KulAi {
  FakeKulAi({
    this.reply = const KulAiReply(
      answer: 'Yapay zekâ metni',
      action: null,
      remaining: 29,
    ),
    this.failure,
    this.pending,
  });

  final KulAiReply reply;
  final KulAiFailure? failure;

  /// Verilirse cevap bu tamamlanana kadar bekler.
  final Completer<void>? pending;

  final questions = <String>[];
  final histories = <List<KulAiTurn>>[];
  final voices = <bool>[];

  @override
  Future<KulAiReply> ask({
    required String question,
    required List<KulAiTurn> history,
    bool voice = false,
  }) async {
    voices.add(voice);
    questions.add(question);
    histories.add(history);
    await pending?.future;
    final failure = this.failure;
    if (failure != null) throw KulAiException(failure);
    return reply;
  }
}
