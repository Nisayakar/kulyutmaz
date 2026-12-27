import '../widgets/kul_mascot.dart';
import 'kul_answer.dart';

enum KulVoicePhase {
  starting,
  listening,
  thinking,
  speaking,
  paused,
  noPermission,
  unavailable,
}

class KulVoiceModeState {
  const KulVoiceModeState({
    this.phase = KulVoicePhase.starting,
    this.heardText = '',
    this.replyText = '',
    this.replyAction,
    this.mood = KulMood.happy,
    this.soundLevel = 0,
    this.permissionBlocked = false,
    this.ttsMissing = false,
  });

  final KulVoicePhase phase;

  /// Kullanıcının son söylediği.
  final String heardText;

  /// Kül'ün son cevabı.
  final String replyText;

  /// Son cevabın ekran düğmesi.
  final KulAction? replyAction;

  /// Son cevabın ifadesi.
  final KulMood mood;

  /// 0–1 arası mikrofon ses düzeyi.
  final double soundLevel;

  /// Mikrofon izni kalıcı olarak reddedildi.
  final bool permissionBlocked;

  /// Telefonda Türkçe ses yok.
  final bool ttsMissing;

  /// [replyText] verilirse [replyAction] da onunla birlikte değişir.
  KulVoiceModeState copyWith({
    KulVoicePhase? phase,
    String? heardText,
    String? replyText,
    KulAction? replyAction,
    KulMood? mood,
    double? soundLevel,
    bool? permissionBlocked,
    bool? ttsMissing,
  }) => KulVoiceModeState(
    phase: phase ?? this.phase,
    heardText: heardText ?? this.heardText,
    replyText: replyText ?? this.replyText,
    replyAction: replyText == null ? this.replyAction : replyAction,
    mood: mood ?? this.mood,
    soundLevel: soundLevel ?? this.soundLevel,
    permissionBlocked: permissionBlocked ?? this.permissionBlocked,
    ttsMissing: ttsMissing ?? this.ttsMissing,
  );
}
