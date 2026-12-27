import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/kul_answer.dart';
import 'package:kulyutmaz/models/kul_chat.dart';
import 'package:kulyutmaz/providers/kul_chat_controller.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/services/kul_ai_service.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';

import 'helpers/fake_kul_ai.dart';
import 'helpers/test_kul_answers.dart';

({ProviderContainer container, KulChatController chat}) _setUp({
  AppRole role = AppRole.user,
  Duration typingDelay = Duration.zero,
  FakeKulAi? ai,
}) {
  final container = ProviderContainer(
    overrides: [
      kulAiProvider.overrideWithValue(ai ?? FakeKulAi()),
      kulChatProvider.overrideWith(
        () => KulChatController(typingDelay: typingDelay),
      ),
    ],
  );
  addTearDown(container.dispose);
  // autoDispose sağlayıcı test boyunca canlı kalır.
  container.listen(kulChatProvider, (_, _) {});
  final chat = container.read(kulChatProvider.notifier)
    ..start(answers: buildTestKulAnswers(), firstName: 'Elif', role: role);
  return (container: container, chat: chat);
}

void main() {
  KulChatState stateOf(ProviderContainer container) =>
      container.read(kulChatProvider);

  test('start karşılamayı adla ve ilk çipleri ekler', () {
    final (:container, :chat) = _setUp();
    chat.start(answers: const [], firstName: null, role: AppRole.user);
    final state = stateOf(container);

    expect(state.messages, hasLength(1));
    expect(state.messages.single.text, contains('Elif! Ben Kül.'));
    expect(state.mood, KulMood.happy);
    expect(state.suggestions.map((answer) => answer.id), [5, 4, 6, 3, 7, 8]);
  });

  test('ask soru ve cevap balonu ekler', () async {
    final (:container, :chat) = _setUp();
    await chat.ask('ailemi nasıl eklerim');
    final state = stateOf(container);

    expect(state.messages, hasLength(3));
    expect(state.messages[1].fromUser, isTrue);
    expect(state.messages[2].text, 'Cevap 3 metni');
    expect(state.messages[2].action, isNotNull);
    expect(state.mood, KulMood.happy);
    expect(state.suggestions.map((answer) => answer.id), [4, 8]);
  });

  test('yazarken yeni soru gönderilmez', () async {
    final (:container, :chat) = _setUp(
      typingDelay: const Duration(milliseconds: 20),
    );
    final pending = chat.ask('selam');
    expect(stateOf(container).isTyping, isTrue);
    await chat.ask('naber');
    expect(stateOf(container).messages, hasLength(2));

    await pending;
    expect(stateOf(container).isTyping, isFalse);
    expect(stateOf(container).messages, hasLength(3));
  });

  test('emin olunmayan soruda seçenekler dolar', () async {
    final (:container, :chat) = _setUp();
    await chat.ask('kargo mesajı ödeme istiyor bugün');
    final last = stateOf(container).messages.last;

    expect(last.text, startsWith('Tam emin olamadım Elif.'));
    expect(last.choices, isNotEmpty);
    expect(last.mood, KulMood.alert);
  });

  test('bilinmeyen soruda sıradaki ilk 3 cevap gelir', () async {
    final (:container, :chat) = _setUp();
    await chat.ask('yarın hava nasıl olacak');
    final last = stateOf(container).messages.last;

    expect(last.text, startsWith('Bunu henüz bilmiyorum.'));
    expect(last.choices.map((answer) => answer.id), [5, 4, 6]);
    expect(last.mood, KulMood.calm);
  });

  test('choose eşleştirmeden cevap verir', () async {
    final (:container, :chat) = _setUp();
    final answer = buildTestKulAnswers().first;
    await chat.choose(answer);
    final messages = stateOf(container).messages;

    expect(messages[1].text, 'Merhaba');
    expect(messages[2].text, contains('Elif! Seni gördüğüme sevindim.'));
    expect(stateOf(container).suggestions, hasLength(6));
  });

  test('en fazla 60 mesaj tutulur', () async {
    final (:container, :chat) = _setUp();
    for (var i = 0; i < 30; i++) {
      await chat.ask('selam');
    }
    final messages = stateOf(container).messages;

    expect(messages, hasLength(60));
    expect(messages.first.id, 1);
  });

  test('boş soru eklenmez', () async {
    final (:container, :chat) = _setUp();
    await chat.ask('   ');
    expect(stateOf(container).messages, hasLength(1));
  });

  test('aile üyesine analiz düğmesi çıkmaz', () async {
    final (:container, :chat) = _setUp(role: AppRole.familyViewer);
    await chat.ask('mesaj analiz etmek istiyorum');
    final last = stateOf(container).messages.last;

    expect(last.text, 'Cevap 4 metni');
    expect(last.action, isNull);
  });

  group('yapay zekâ', () {
    const unsure = 'kargo mesajı ödeme istiyor bugün';
    const unknown = 'Elif yarın hava nasıl, numaram 0532 123 45 67';

    ({ProviderContainer container, KulChatController chat}) setUpAi(
      FakeKulAi ai, {
      AppRole role = AppRole.user,
    }) {
      final setup = _setUp(ai: ai, role: role);
      setup.chat.setAiEnabled(true);
      return setup;
    }

    test('güçlü eşleşmede çağrılmaz', () async {
      final ai = FakeKulAi();
      final (:container, :chat) = setUpAi(ai);
      await chat.ask('ailemi nasıl eklerim');

      expect(ai.questions, isEmpty);
      expect(stateOf(container).messages.last.fromAi, isFalse);
    });

    test('bilinmeyen soru maskelenip adsız gönderilir', () async {
      final ai = FakeKulAi(
        reply: const KulAiReply(
          answer: 'Bunu bilmiyorum.',
          action: null,
          remaining: 4,
        ),
      );
      final (:container, :chat) = setUpAi(ai);
      final chips = stateOf(container).suggestions;
      await chat.ask(unknown);
      final last = stateOf(container).messages.last;

      expect(ai.questions, ['{ad} yarın hava nasıl, numaram [TELEFON]']);
      expect(ai.histories.single, hasLength(1));
      expect(ai.histories.single.single.text, isNot(contains('Elif')));
      expect(last.text, 'Bunu bilmiyorum.');
      expect(last.fromAi, isTrue);
      expect(last.maskedCount, 1);
      expect(last.remaining, 4);
      expect(last.mood, KulMood.calm);
      expect(last.choices, isEmpty);
      expect(stateOf(container).suggestions, chips);
    });

    test('yakın hazır cevaplar seçenek olur, düğme role uyar', () async {
      const reply = KulAiReply(
        answer: 'Dikkat et {ad}.',
        action: KulAction.analyze,
        remaining: 20,
      );
      final (:container, :chat) = setUpAi(FakeKulAi(reply: reply));
      await chat.ask(unsure);
      final last = stateOf(container).messages.last;

      expect(last.text, 'Dikkat et Elif.');
      expect(last.choices, isNotEmpty);
      expect(last.choices.length, lessThanOrEqualTo(3));
      expect(last.action, KulAction.analyze);
      expect(last.mood, KulMood.scan);

      final family = setUpAi(
        FakeKulAi(reply: reply),
        role: AppRole.familyViewer,
      );
      await family.chat.ask(unsure);
      expect(stateOf(family.container).messages.last.action, isNull);
    });

    test('günlük hak dolunca seçenekler gösterilir', () async {
      final (:container, :chat) = setUpAi(
        FakeKulAi(failure: KulAiFailure.quota),
      );
      await chat.ask('yarın hava nasıl olacak');
      final last = stateOf(container).messages.last;

      expect(last.text, startsWith('Bugün epey konuştuk Elif,'));
      expect(last.text, isNot(contains('hak')));
      expect(last.mood, KulMood.sleepy);
      expect(last.choices.map((answer) => answer.id), [5, 4, 6]);
      expect(last.fromAi, isFalse);
    });

    for (final failure in [KulAiFailure.offline, KulAiFailure.unavailable]) {
      test('${failure.name}: eski cevap verilir', () async {
        final (:container, :chat) = setUpAi(FakeKulAi(failure: failure));
        await chat.ask('yarın hava nasıl olacak');
        final last = stateOf(container).messages.last;

        expect(last.text, startsWith('Bunu henüz bilmiyorum.'));
        expect(last.choices.map((answer) => answer.id), [5, 4, 6]);
        expect(stateOf(container).isThinking, isFalse);
      });
    }

    test('sesli soruda voice gönderilir ve beklenmez', () async {
      final ai = FakeKulAi();
      final (:container, :chat) = _setUp(
        ai: ai,
        typingDelay: const Duration(minutes: 1),
      );
      chat.setAiEnabled(true);

      await chat.ask('yarın hava nasıl olacak', voice: true);
      expect(ai.voices, [true]);
      expect(stateOf(container).messages.last.fromAi, isTrue);
      // Hazır cevap da sesli modda beklemeden gelir.
      await chat.ask('selam', voice: true);
      expect(stateOf(container).messages, hasLength(5));
    });

    test('yazılı soruda voice gönderilmez', () async {
      final ai = FakeKulAi();
      final (container: _, :chat) = setUpAi(ai);
      await chat.ask('yarın hava nasıl olacak');
      expect(ai.voices, [false]);
    });

    test('yapay zekânın seçtiği ifade kullanılır', () async {
      final (:container, :chat) = setUpAi(
        FakeKulAi(
          reply: const KulAiReply(
            answer: 'Hemen bankanı ara!',
            action: KulAction.analyze,
            remaining: 10,
            mood: KulMood.alarm,
          ),
        ),
      );
      await chat.ask('yarın hava nasıl olacak');

      expect(stateOf(container).messages.last.mood, KulMood.alarm);
      expect(stateOf(container).mood, KulMood.alarm);
    });

    test('kapalıyken çağrılmaz', () async {
      final ai = FakeKulAi();
      final (:container, :chat) = setUpAi(ai);
      chat.setAiEnabled(false);
      await chat.ask(unknown);

      expect(ai.questions, isEmpty);
      expect(
        stateOf(container).messages.last.text,
        startsWith('Bunu henüz bilmiyorum.'),
      );
    });

    test('beklerken düşünür ve yeni soru almaz', () async {
      final pending = Completer<void>();
      final ai = FakeKulAi(pending: pending);
      final (:container, :chat) = setUpAi(ai);
      final asking = chat.ask(unknown);

      expect(stateOf(container).isThinking, isTrue);
      expect(stateOf(container).isTyping, isTrue);
      await chat.ask('selam');
      expect(stateOf(container).messages, hasLength(2));

      pending.complete();
      await asking;
      expect(stateOf(container).isThinking, isFalse);
      expect(stateOf(container).isTyping, isFalse);
      expect(stateOf(container).messages, hasLength(3));
    });

    test('updateAnswers ile eklenen soru hazır cevapla eşleşir', () async {
      final ai = FakeKulAi();
      final (:container, :chat) = setUpAi(ai);
      chat.updateAnswers([
        ...buildTestKulAnswers(),
        kulAnswer(50, 'En sevdiğin renk', ['en sevdiğin renk'], sortOrder: 1),
      ]);
      expect(stateOf(container).suggestions.first.id, 50);

      await chat.ask('en sevdiğin renk');
      expect(stateOf(container).messages.last.text, 'Cevap 50 metni');
      expect(ai.questions, isEmpty);
    });
  });
}
