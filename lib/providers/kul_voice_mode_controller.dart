import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../models/kul_chat.dart';
import '../models/kul_voice_mode.dart';
import '../services/kul_matcher.dart';
import '../services/kul_voice.dart';
import '../widgets/kul_mascot.dart';
import 'kul_chat_controller.dart';
import 'kul_provider.dart';
import 'sms_protection_provider.dart';

/// Sesli modun eller serbest döngüsü: dinle, sor, oku, yeniden dinle.
class KulVoiceModeController extends Notifier<KulVoiceModeState> {
  /// Art arda bu kadar boş dinlemeden sonra duraklatılır.
  static const _maxEmptyListens = 2;

  late KulVoice _voice;
  String? _firstName;
  bool _opened = false;
  int _emptyListens = 0;

  /// Her yeni aşamada artar; eski aşamadan geç gelen sonuçlar yok sayılır.
  int _turn = 0;

  @override
  KulVoiceModeState build() {
    _voice = ref.watch(kulVoiceProvider);
    // Sesli konuşulanlar yazışmaya eklenir; yazışma bu sırada silinmesin.
    ref.listen(kulChatProvider, (_, _) {});
    ref.onDispose(() => _turn++);
    return const KulVoiceModeState();
  }

  /// Ekran açılınca bir kez: izin hazırlanır, selam verilir, dinlenir.
  Future<void> open({required String? firstName}) async {
    if (_opened) return;
    _opened = true;
    _firstName = firstName;
    await _begin(greet: true);
  }

  /// Mikrofon düğmesi.
  void toggleMic() {
    switch (state.phase) {
      case KulVoicePhase.listening:
        _turn++;
        unawaited(_voice.stopListening());
        state = state.copyWith(phase: KulVoicePhase.paused, soundLevel: 0);
      case KulVoicePhase.unavailable:
        break;
      case KulVoicePhase.starting ||
          KulVoicePhase.thinking ||
          KulVoicePhase.speaking ||
          KulVoicePhase.paused ||
          KulVoicePhase.noPermission:
        _emptyListens = 0;
        unawaited(_begin(greet: false));
    }
  }

  /// Dinleme ve okuma durur; kendiliğinden yeniden başlamaz.
  void pause() {
    if (state.phase == KulVoicePhase.noPermission ||
        state.phase == KulVoicePhase.unavailable) {
      return;
    }
    leave();
    state = state.copyWith(phase: KulVoicePhase.paused, soundLevel: 0);
  }

  /// Ekrandan çıkarken; `dispose` içinden de çağrıldığı için durum değişmez.
  void leave() {
    _turn++;
    unawaited(_voice.stopListening());
    unawaited(_voice.stopSpeaking());
  }

  Future<void> openSettings() =>
      ref.read(permissionServiceProvider).openSettings();

  bool _stale(int turn) => !ref.mounted || turn != _turn;

  Future<void> _begin({required bool greet}) async {
    final turn = ++_turn;
    await _voice.stopSpeaking();
    if (_stale(turn)) return;
    final status = await _voice.prepareMic();
    if (_stale(turn)) return;

    switch (status) {
      case KulMicStatus.denied || KulMicStatus.permanentlyDenied:
        state = state.copyWith(
          phase: KulVoicePhase.noPermission,
          permissionBlocked: status == KulMicStatus.permanentlyDenied,
        );
      case KulMicStatus.unavailable:
        state = state.copyWith(phase: KulVoicePhase.unavailable);
      case KulMicStatus.ready:
        if (greet) {
          await _greet(turn);
        } else {
          _listen();
        }
    }
  }

  Future<void> _greet(int turn) async {
    // Selam, seçili ses uygulandıktan sonra okunur.
    await ref.read(kulVoiceSettingsProvider.future);
    if (_stale(turn)) return;
    await _read(
      turn,
      kulFillTemplate(
        AppStrings.kulVoiceGreeting,
        firstName: _firstName,
        now: DateTime.now(),
      ),
    );
  }

  /// Metni okur, bitince dinlemeye döner. Türkçe ses yoksa hemen döner.
  Future<void> _read(int turn, String text) async {
    final spoken = await _voice.speak(text);
    if (_stale(turn)) return;
    if (spoken) {
      await _silence();
      if (_stale(turn)) return;
    } else {
      state = state.copyWith(ttsMissing: true);
    }
    _listen();
  }

  Future<void> _silence() {
    final speaking = _voice.isSpeaking;
    if (!speaking.value) return Future.value();
    final done = Completer<void>();
    void listener() {
      if (speaking.value) return;
      speaking.removeListener(listener);
      done.complete();
    }

    speaking.addListener(listener);
    return done.future;
  }

  void _listen() {
    final turn = ++_turn;
    var heard = '';
    state = state.copyWith(phase: KulVoicePhase.listening, soundLevel: 0);
    unawaited(
      _voice.listen(
        onResult: (words, _) {
          if (_stale(turn) || words.isEmpty) return;
          heard = words.length > kulMaxQuestionLength
              ? words.substring(0, kulMaxQuestionLength)
              : words;
          state = state.copyWith(heardText: heard);
        },
        onSoundLevel: (level) {
          if (_stale(turn)) return;
          // Android yaklaşık −2 ile 10 arası değer verir.
          state = state.copyWith(soundLevel: ((level + 2) / 12).clamp(0, 1));
        },
        onDone: () {
          if (_stale(turn)) return;
          _finishListening(heard.trim());
        },
      ),
    );
  }

  void _finishListening(String words) {
    _turn++;
    if (words.isNotEmpty) {
      _emptyListens = 0;
      unawaited(_ask(words));
    } else if (++_emptyListens < _maxEmptyListens) {
      _listen();
    } else {
      _emptyListens = 0;
      state = state.copyWith(phase: KulVoicePhase.paused, soundLevel: 0);
    }
  }

  Future<void> _ask(String question) async {
    final turn = ++_turn;
    state = state.copyWith(
      phase: KulVoicePhase.thinking,
      heardText: question,
      replyText: '',
      soundLevel: 0,
    );
    final chat = ref.read(kulChatProvider.notifier);
    // Yazışmada sorulan bir soru sürüyorsa önce o biter.
    await chat.idle;
    if (_stale(turn)) return;
    await chat.ask(question, voice: true);
    if (_stale(turn)) return;

    final KulChatMessage? reply = ref.read(kulChatProvider).messages.lastOrNull;
    if (reply == null || reply.fromUser) {
      _listen();
      return;
    }
    state = state.copyWith(
      phase: KulVoicePhase.speaking,
      replyText: reply.text,
      replyAction: reply.action,
      mood: reply.mood ?? KulMood.calm,
    );
    await _read(turn, reply.text);
  }
}

final kulVoiceModeProvider =
    NotifierProvider.autoDispose<KulVoiceModeController, KulVoiceModeState>(
      KulVoiceModeController.new,
    );
