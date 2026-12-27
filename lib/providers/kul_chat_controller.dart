import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../models/app_role.dart';
import '../models/kul_answer.dart';
import '../models/kul_chat.dart';
import '../services/kul_actions.dart';
import '../services/kul_ai_payload.dart';
import '../services/kul_ai_service.dart';
import '../services/kul_matcher.dart';
import '../widgets/kul_mascot.dart';
import 'kul_provider.dart';

/// Kullanıcının yazabileceği en uzun soru.
const kulMaxQuestionLength = 200;

const _maxMessages = 60;
const _initialChipCount = 6;
const _followUpChipCount = 4;
const _fallbackChoiceCount = 3;

/// Yazışma yalnızca bellekte tutulur; ekran kapanınca silinir.
class KulChatController extends Notifier<KulChatState> {
  KulChatController({this.typingDelay = const Duration(milliseconds: 600)});

  /// Cevaptan önce "yazıyor" göstergesinin kaldığı süre.
  Duration typingDelay;

  List<KulAnswer> _answers = const [];
  String? _firstName;
  AppRole _role = AppRole.user;
  bool _started = false;
  int _nextId = 0;
  Timer? _timer;
  Future<void> _current = Future.value();

  /// Süren cevap bitince tamamlanır.
  Future<void> get idle => _current;

  /// Ayar okunana kadar yapay zekâya bir şey gönderilmez.
  bool _aiEnabled = false;

  @override
  KulChatState build() {
    ref.onDispose(() => _timer?.cancel());
    return const KulChatState();
  }

  void start({
    required List<KulAnswer> answers,
    required String? firstName,
    required AppRole role,
  }) {
    if (_started) return;
    _started = true;
    _firstName = firstName;
    _role = role;
    _answers = _visible(answers);
    state = state.copyWith(suggestions: _initialSuggestions());
    _addKulMessage(_fill(AppStrings.kulWelcome), KulMood.happy);
  }

  /// Sohbet açıkken yenilenen cevap listesi.
  void updateAnswers(List<KulAnswer> answers) {
    if (!_started) return;
    _answers = _visible(answers);
    // Henüz yalnızca karşılama varsa çipler de yenilenir.
    final messages = state.messages;
    if (messages.length == 1 && !messages.single.fromUser) {
      state = state.copyWith(suggestions: _initialSuggestions());
    }
  }

  void setAiEnabled(bool value) => _aiEnabled = value;

  /// [voice] sesli moddan gelen soru: bekleme yapılmaz, kısa cevap istenir.
  Future<void> ask(String text, {bool voice = false}) {
    var question = text.trim();
    if (question.length > kulMaxQuestionLength) {
      question = question.substring(0, kulMaxQuestionLength).trim();
    }
    if (question.isEmpty || state.isTyping) return Future.value();
    final previous = state.messages;
    _addUserMessage(question);
    final result = ref.read(kulMatcherProvider).match(question, _answers);
    final best = result.best;
    final delay = voice ? Duration.zero : typingDelay;
    if (best != null) {
      return _current = _reply(delay, () => _giveAnswer(best.answer));
    }
    if (_aiEnabled) {
      return _current = _askAi(question, previous, result, delay, voice);
    }
    return _current = _reply(delay, () => _giveFallback(result));
  }

  /// Çipe dokunma: cevap eşleştirme yapılmadan verilir.
  Future<void> choose(KulAnswer answer) {
    if (state.isTyping) return Future.value();
    _addUserMessage(answer.title);
    return _current = _reply(typingDelay, () => _giveAnswer(answer));
  }

  List<KulAnswer> _visible(List<KulAnswer> answers) =>
      [
        // Önbellekte başka role ait cevap kalmış olabilir.
        for (final answer in answers)
          if (answer.isActive && answer.roles.contains(_role)) answer,
      ]..sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        return order != 0 ? order : a.id.compareTo(b.id);
      });

  Future<void> _reply(Duration delay, void Function() respond) {
    if (delay == Duration.zero) {
      respond();
      return Future.value();
    }
    state = state.copyWith(isTyping: true);
    return _delay(delay).then((_) {
      state = state.copyWith(isTyping: false);
      respond();
    });
  }

  Future<void> _delay(Duration delay) {
    if (delay == Duration.zero) return Future.value();
    final done = Completer<void>();
    _timer = Timer(delay, done.complete);
    return done.future;
  }

  Future<void> _askAi(
    String question,
    List<KulChatMessage> previous,
    KulMatchResult result,
    Duration delay,
    bool voice,
  ) async {
    final ai = ref.read(kulAiProvider);
    state = state.copyWith(isTyping: true, isThinking: true);

    KulAiReply? reply;
    KulAiFailure? failure;
    Future<void> request() async {
      try {
        reply = await ai.ask(
          question: kulAiQuestion(question, firstName: _firstName),
          history: kulAiHistory(previous, firstName: _firstName),
          voice: voice,
        );
      } on KulAiException catch (error) {
        failure = error.failure;
      }
    }

    await Future.wait([request(), _delay(delay)]);
    if (!ref.mounted) return;
    state = state.copyWith(isTyping: false, isThinking: false);

    final answer = reply;
    if (answer != null) {
      _giveAiAnswer(
        answer,
        choices: [for (final match in result.suggestions) match.answer],
        maskedCount: kulAiMaskedCount(question, firstName: _firstName),
      );
    } else if (failure == KulAiFailure.quota) {
      _addKulMessage(
        _fill(AppStrings.kulAiQuota),
        KulMood.sleepy,
        choices: _fallbackChoices(result),
      );
    } else {
      _giveFallback(result);
    }
  }

  void _giveAiAnswer(
    KulAiReply reply, {
    required List<KulAnswer> choices,
    required int maskedCount,
  }) {
    final action = reply.action;
    _addKulMessage(
      _fill(reply.answer),
      reply.mood ?? (action == KulAction.analyze ? KulMood.scan : KulMood.calm),
      action: _allowed(action),
      choices: choices,
      fromAi: true,
      maskedCount: maskedCount,
      remaining: reply.remaining,
    );
  }

  /// Hazır cevap bulunamadığında yapay zekâsız karşılık.
  void _giveFallback(KulMatchResult result) {
    final unsure = result.suggestions.isNotEmpty;
    _addKulMessage(
      _fill(unsure ? AppStrings.kulUnsure : AppStrings.kulUnknown),
      unsure ? KulMood.alert : KulMood.calm,
      choices: _fallbackChoices(result),
    );
  }

  List<KulAnswer> _fallbackChoices(KulMatchResult result) =>
      result.suggestions.isNotEmpty
      ? [for (final match in result.suggestions) match.answer]
      : _answers.take(_fallbackChoiceCount).toList();

  /// Kullanıcının rolünde yolu olmayan eylem düğme olmaz.
  KulAction? _allowed(KulAction? action) =>
      action != null && kulActionPath(action, _role) != null ? action : null;

  void _giveAnswer(KulAnswer answer) {
    state = state.copyWith(
      suggestions: answer.category == KulCategory.sohbet
          ? _initialSuggestions()
          : _answers
                .where(
                  (other) =>
                      other.category == answer.category &&
                      other.id != answer.id,
                )
                .take(_followUpChipCount)
                .toList(),
    );
    _addKulMessage(
      _fill(answer.answer),
      answer.mood,
      action: _allowed(answer.action),
    );
  }

  List<KulAnswer> _initialSuggestions() => _answers
      .where((answer) => answer.category != KulCategory.sohbet)
      .take(_initialChipCount)
      .toList();

  String _fill(String text) =>
      kulFillTemplate(text, firstName: _firstName, now: DateTime.now());

  void _addUserMessage(String text) =>
      _add(KulChatMessage(id: _nextId++, fromUser: true, text: text));

  void _addKulMessage(
    String text,
    KulMood mood, {
    KulAction? action,
    List<KulAnswer> choices = const [],
    bool fromAi = false,
    int maskedCount = 0,
    int? remaining,
  }) {
    _add(
      KulChatMessage(
        id: _nextId++,
        fromUser: false,
        text: text,
        mood: mood,
        action: action,
        choices: choices,
        fromAi: fromAi,
        maskedCount: maskedCount,
        remaining: remaining,
      ),
    );
    state = state.copyWith(mood: mood);
  }

  void _add(KulChatMessage message) {
    final messages = [...state.messages, message];
    state = state.copyWith(
      messages: List.unmodifiable(
        messages.sublist(math.max(0, messages.length - _maxMessages)),
      ),
    );
  }
}
