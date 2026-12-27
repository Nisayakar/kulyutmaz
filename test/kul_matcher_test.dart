import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/kul_matcher.dart';

import 'helpers/test_kul_answers.dart';

void main() {
  final answers = buildTestKulAnswers();
  const matcher = KulMatcher();

  String? matched(String question) =>
      matcher.match(question, answers).best?.answer.title;

  test('kulTokens durak kelimeleri ve noktalamayı atar, sadeleştirir', () {
    expect(kulTokens('Kül, ailemi nasıl eklerim?'), ['ailemi', 'eklerim']);
    expect(kulTokens('ŞİFREMİ değiştir!!'), ['sifremi', 'degistir']);
  });

  test('kulWordSimilarity', () {
    expect(kulWordSimilarity('aile', 'aile'), 1);
    expect(kulWordSimilarity('aileme', 'ailemi'), 0.9);
    expect(kulWordSimilarity('sifremi', 'sifre'), 0.9);
    expect(kulWordSimilarity('merhba', 'merhaba'), 0.8);
    expect(kulWordSimilarity('hava', 'kod'), 0);
    expect(kulWordSimilarity('kargo', 'karga'), 0.9);
    expect(kulWordSimilarity('selam', 'kalem'), 0);
  });

  test('kulPhraseSimilarity Dice katsayısıdır', () {
    expect(
      kulPhraseSimilarity(
        kulTokens('aileme kod yollamak istiyorum'),
        kulTokens('aileme kod göndermek istiyorum'),
      ),
      0.75,
    );
    expect(kulPhraseSimilarity(const [], const ['kod']), 0);
    expect(kulPhraseSimilarity(const ['kod'], const []), 0);
  });

  test('selamlaşma ve yazım hatası', () {
    expect(matched('selam'), 'Merhaba');
    expect(matched('merhba'), 'Merhaba');
  });

  test('eşit puanda sıra numarası küçük olan seçilir', () {
    expect(matched('Merhaba Kül nasılsın'), 'Nasılsın?');
  });

  test('farklı söyleyişler aynı cevabı getirir', () {
    expect(matched('Ailemi nasıl eklerim?'), 'Ailemi nasıl eklerim?');
    expect(matched('anneme davet nasıl gönderirim'), 'Ailemi nasıl eklerim?');
    expect(matched('aileme kod yollamak istiyorum'), 'Ailemi nasıl eklerim?');
  });

  test('ilgisiz soruda eşleşme ve öneri yoktur', () {
    final result = matcher.match('yarın hava nasıl olacak', answers);
    expect(result.best, isNull);
    expect(result.suggestions, isEmpty);
  });

  test('emin olunmayan soruda en fazla 3 öneri gelir', () {
    final result = matcher.match('kargo mesajı ödeme istiyor bugün', answers);
    expect(result.best, isNull);
    expect(result.suggestions, isNotEmpty);
    expect(result.suggestions.length, lessThanOrEqualTo(3));
    for (final match in result.suggestions) {
      expect(match.score, inInclusiveRange(0.35, 0.5999));
    }
  });

  test('boş metin eşleşmez', () {
    final result = matcher.match('  ?! ', answers);
    expect(result.best, isNull);
    expect(result.suggestions, isEmpty);
  });

  test('aynı soru aynı sonucu verir', () {
    final first = matcher.match('mesaj kontrol', answers);
    final second = matcher.match('mesaj kontrol', answers);
    expect(second.best?.answer.id, first.best?.answer.id);
    expect(second.best?.score, first.best?.score);
  });
}
