import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kul_answer.dart';
import '../widgets/kul_mascot.dart';

/// Yapay zekâya gönderilen yazışmanın bir mesajı.
class KulAiTurn {
  const KulAiTurn({required this.fromUser, required this.text});

  final bool fromUser;
  final String text;

  Map<String, dynamic> toJson() => {'fromUser': fromUser, 'text': text};
}

class KulAiReply {
  const KulAiReply({
    required this.answer,
    required this.action,
    required this.remaining,
    this.mood,
  });

  /// Cevap boşsa veya biçim bozuksa [FormatException] fırlatır.
  factory KulAiReply.fromJson(Object? json) {
    if (json case {
      'answer': final String answer,
      'remaining': final int remaining,
    } when answer.trim().isNotEmpty) {
      final action = json['action'];
      final mood = json['mood'];
      return KulAiReply(
        answer: answer.trim(),
        action: action is String ? KulAction.fromCode(action) : null,
        remaining: remaining,
        mood: mood is String ? KulMood.values.asNameMap()[mood] : null,
      );
    }
    throw const FormatException('Bozuk yapay zekâ cevabı');
  }

  final String answer;
  final KulAction? action;

  /// Yapay zekânın seçtiği ruh hâli; bilinmiyorsa null.
  final KulMood? mood;

  /// Bugün kalan soru hakkı.
  final int remaining;
}

enum KulAiFailure { quota, offline, unavailable }

class KulAiException implements Exception {
  const KulAiException(this.failure);

  final KulAiFailure failure;
}

/// Yakalanan hatanın Kül'ün davranışını belirleyen karşılığı.
KulAiFailure kulAiFailureFor(Object error) {
  var cause = error;
  if (error is FunctionException) {
    if (error.status == 429) return KulAiFailure.quota;
    // Durum 0: istek sunucuya ulaşmadı, asıl hata `details` içindedir.
    if (error.status != 0) return KulAiFailure.unavailable;
    cause = error.details as Object? ?? error;
  }
  if (cause is SocketException || cause is TimeoutException) {
    return KulAiFailure.offline;
  }
  final text = cause.toString();
  return text.contains('ClientException') ||
          text.contains('SocketException') ||
          text.contains('Failed host lookup')
      ? KulAiFailure.offline
      : KulAiFailure.unavailable;
}

abstract class KulAi {
  /// Başarısızlıkta yalnızca [KulAiException] fırlatır.
  /// [voice] sesli modda daha kısa cevap ister.
  Future<KulAiReply> ask({
    required String question,
    required List<KulAiTurn> history,
    bool voice = false,
  });
}
