import 'package:flutter/foundation.dart';
import 'package:kulyutmaz/services/kul_voice.dart';

class FakeKulVoice implements KulVoice {
  FakeKulVoice({this.hasTurkishVoice = true, this.voices = const []});

  final bool hasTurkishVoice;
  final List<KulVoiceOption> voices;
  final speakingNotifier = ValueNotifier(false);
  String? voiceName;
  double? pitch;

  /// `speak` anında uygulanmış olan sesler.
  final spokenVoices = <String?>[];
  final spoken = <String>[];
  int stopCount = 0;
  KulMicStatus micStatus = KulMicStatus.ready;
  void Function(String words, bool isFinal)? onResult;
  VoidCallback? onDone;
  void Function(double level)? onSoundLevel;
  int listenCount = 0;

  /// Okumanın bittiğini bildirir.
  void completeSpeaking() => speakingNotifier.value = false;

  void emitSoundLevel(double level) => onSoundLevel?.call(level);

  @override
  Future<KulMicStatus> prepareMic() async => micStatus;

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required VoidCallback onDone,
    void Function(double level)? onSoundLevel,
  }) async {
    listenCount++;
    this.onSoundLevel = onSoundLevel;
    this.onResult = onResult;
    this.onDone = onDone;
  }

  @override
  Future<void> stopListening() async => onDone?.call();

  @override
  Future<bool> speak(String text) async {
    spoken.add(text);
    spokenVoices.add(voiceName);
    speakingNotifier.value = hasTurkishVoice;
    return hasTurkishVoice;
  }

  @override
  Future<void> stopSpeaking() async {
    stopCount++;
    speakingNotifier.value = false;
  }

  @override
  Future<List<KulVoiceOption>> turkishVoices() async => voices;

  @override
  Future<void> applyVoice({String? name, required double pitch}) async {
    voiceName = name;
    this.pitch = pitch;
  }

  @override
  ValueListenable<bool> get isSpeaking => speakingNotifier;
}
