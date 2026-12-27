import 'dart:math' as math;

import '../core/utils/text_normalizer.dart';
import '../models/kul_answer.dart';

/// Anlam taşımayan sık kelimeler, sadeleştirilmiş hâlleriyle.
const _stopWords = {
  've', 'ile', 'bir', 'bu', 'su', 'o', 'mi', 'mu', 'da', 'de', 'ki', 'icin', //
  'ama', 'ya', 'cok', 'gibi', 'acaba', 'lutfen', 'kul', 'ben', 'sen', 'bana',
  'sana', 'beni', 'seni', 'ne', 'nasil',
};

final _separator = RegExp(r'[^a-z0-9]+');

/// Sadeleştirilmiş, durak kelimeleri atılmış kelimeler.
List<String> kulTokens(String text) => [
  for (final word in foldText(text).split(_separator))
    if (word.isNotEmpty && !_stopWords.contains(word)) word,
];

double kulWordSimilarity(String a, String b) {
  if (a == b) return 1;
  final shorter = math.min(a.length, b.length);
  final isTypo = shorter >= 5 && _withinOneEdit(a, b);
  // Ortadaki eksik veya fazla harf ek değil yazım hatasıdır; ön ek kuralı
  // `merhba` ~ `merhaba` çiftine de 0,9 verirdi.
  final isInnerTypo =
      isTypo && a.length != b.length && !a.startsWith(b) && !b.startsWith(a);
  if (!isInnerTypo && shorter >= 4) {
    var prefix = 0;
    while (prefix < shorter && a[prefix] == b[prefix]) {
      prefix++;
    }
    if (prefix >= 4 && prefix >= shorter * 0.6) return 0.9;
  }
  return isTypo ? 0.8 : 0;
}

/// Levenshtein uzaklığı 1 veya daha az mı.
bool _withinOneEdit(String a, String b) {
  if ((a.length - b.length).abs() > 1) return false;
  final (short, long) = a.length <= b.length ? (a, b) : (b, a);
  var start = 0;
  while (start < short.length && short[start] == long[start]) {
    start++;
  }
  // İlk farktan sonrası birebir aynı olmalı: değiştirme veya ekleme.
  final skip = short.length == long.length ? 1 : 0;
  if (start == short.length) return true;
  return short.substring(start + skip) == long.substring(start + 1);
}

/// Dice katsayısı: 2 × eşleşme / toplam kelime sayısı.
double kulPhraseSimilarity(List<String> query, List<String> phrase) {
  if (query.isEmpty || phrase.isEmpty) return 0;
  final remaining = [...phrase];
  var total = 0.0;
  for (final word in query) {
    var best = 0.0;
    var bestIndex = -1;
    for (var i = 0; i < remaining.length; i++) {
      final score = kulWordSimilarity(word, remaining[i]);
      if (score > best) {
        best = score;
        bestIndex = i;
      }
    }
    if (bestIndex >= 0) {
      total += best;
      remaining.removeAt(bestIndex);
    }
  }
  return 2 * total / (query.length + phrase.length);
}

double kulAnswerScore(List<String> query, KulAnswer answer) {
  var best = 0.0;
  for (final phrase in [...answer.examples, answer.title]) {
    best = math.max(best, kulPhraseSimilarity(query, kulTokens(phrase)));
  }

  var hits = 0;
  for (final keyword in answer.keywords) {
    final first = kulTokens(keyword).firstOrNull;
    if (first != null &&
        query.any((word) => kulWordSimilarity(word, first) >= 0.9)) {
      hits++;
    }
  }
  return math.min(1, best + math.min(hits, 2) * 0.1);
}

class KulMatch {
  const KulMatch({required this.answer, required this.score});

  final KulAnswer answer;
  final double score;
}

class KulMatchResult {
  const KulMatchResult({this.best, this.suggestions = const []});

  /// Puan [KulMatcher.matchThreshold] ve üzeriyse dolu.
  final KulMatch? best;

  /// [best] yokken, puanı eşiği geçen en fazla 3 cevap.
  final List<KulMatch> suggestions;
}

class KulMatcher {
  static const matchThreshold = 0.60;
  static const suggestThreshold = 0.35;

  const KulMatcher();

  /// [answers] zaten rol ve etkinliğe göre süzülmüş liste.
  KulMatchResult match(String question, List<KulAnswer> answers) {
    final tokens = kulTokens(question);
    if (tokens.isEmpty) return const KulMatchResult();

    final matches =
        [
          for (final answer in answers)
            KulMatch(answer: answer, score: kulAnswerScore(tokens, answer)),
        ]..sort((a, b) {
          var order = b.score.compareTo(a.score);
          if (order == 0) {
            order = a.answer.sortOrder.compareTo(b.answer.sortOrder);
          }
          return order != 0 ? order : a.answer.id.compareTo(b.answer.id);
        });

    final first = matches.firstOrNull;
    if (first != null && first.score >= matchThreshold) {
      return KulMatchResult(best: first);
    }
    return KulMatchResult(
      suggestions: [
        for (final match in matches.take(3))
          if (match.score >= suggestThreshold) match,
      ],
    );
  }
}

/// Günün saatine göre selam.
String kulGreeting(DateTime now) => switch (now.hour) {
  >= 5 && < 11 => 'Günaydın',
  >= 11 && < 17 => 'İyi günler',
  >= 17 && < 22 => 'İyi akşamlar',
  _ => 'İyi geceler',
};

/// `{selam}` ve `{ad}` yer tutucularını doldurur.
String kulFillTemplate(
  String text, {
  required String? firstName,
  required DateTime now,
}) {
  final name = firstName == null || firstName.isEmpty
      ? text.replaceAll(' {ad}', '').replaceAll('{ad}', '')
      : text.replaceAll('{ad}', firstName);
  return name.replaceAll('{selam}', kulGreeting(now));
}
