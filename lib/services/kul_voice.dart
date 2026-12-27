import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'permission_service.dart';

enum KulMicStatus { ready, denied, permanentlyDenied, unavailable }

/// Telefondaki bir konuşma sesi.
class KulVoiceOption {
  const KulVoiceOption({required this.name, required this.locale});

  /// Android ses adı, ör. `tr-tr-x-...-local`.
  final String name;
  final String locale;

  bool get needsNetwork => name.contains('network');
}

/// Kül'ün dinleme ve konuşma işlemleri. Hiçbir metot fırlatmaz.
abstract class KulVoice {
  /// Mikrofon izni ve ses tanımanın başlatılması.
  Future<KulMicStatus> prepareMic();

  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required VoidCallback onDone,
    void Function(double level)? onSoundLevel,
  });

  Future<void> stopListening();

  /// Türkçe ses yoksa `false`.
  Future<bool> speak(String text);

  Future<void> stopSpeaking();

  /// Telefondaki Türkçe sesler, ada göre sıralı. Alınamazsa boş liste.
  Future<List<KulVoiceOption>> turkishVoices();

  /// [name] null veya listede yoksa telefonun varsayılan Türkçe sesi.
  Future<void> applyVoice({String? name, required double pitch});

  /// Kül o anda konuşuyor mu?
  ValueListenable<bool> get isSpeaking;
}

/// Telefonun ses tanıma ve konuşma servisleri.
class DeviceKulVoice implements KulVoice {
  DeviceKulVoice(this._permissions) {
    _tts
      ..setStartHandler(() => _isSpeaking.value = true)
      ..setCompletionHandler(() => _isSpeaking.value = false)
      ..setCancelHandler(() => _isSpeaking.value = false)
      ..setErrorHandler((_) => _isSpeaking.value = false);
  }

  static const _language = 'tr-TR';
  static const _listenFor = Duration(seconds: 20);
  static const _pauseFor = Duration(seconds: 3);

  /// Dinleme bittikten sonra son sonucun beklendiği en uzun süre.
  static const _finalResultWait = Duration(milliseconds: 2500);

  final PermissionService _permissions;
  final _speech = SpeechToText();
  final _tts = FlutterTts();
  final _isSpeaking = ValueNotifier(false);

  String? _voiceName;
  double _pitch = 1;
  List<KulVoiceOption> _voices = const [];

  VoidCallback? _onDone;
  Timer? _doneTimer;
  bool _speechReady = false;
  bool? _ttsReady;

  /// Bu dinlemenin başladığı bildirildi mi.
  bool _sessionStarted = false;

  /// `stopSpeaking` sonrasında bekleyen okumanın başlamasını engeller.
  int _speakRequest = 0;

  @override
  Future<KulMicStatus> prepareMic() async {
    try {
      final permission = await _permissions.requestMicrophone();
      if (permission.isPermanentlyDenied) return KulMicStatus.permanentlyDenied;
      if (!permission.isGranted) return KulMicStatus.denied;
      if (!_speechReady) {
        _speechReady = await _speech.initialize(
          onStatus: _onStatus,
          onError: (_) => _finish(),
        );
      }
      return _speechReady ? KulMicStatus.ready : KulMicStatus.unavailable;
    } catch (error) {
      debugPrint('Ses tanıma başlatılamadı: $error');
      return KulMicStatus.unavailable;
    }
  }

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required VoidCallback onDone,
    void Function(double level)? onSoundLevel,
  }) async {
    _doneTimer?.cancel();
    _onDone = onDone;
    _sessionStarted = false;
    try {
      final locales = await _speech.locales();
      final turkish = locales
          .where((locale) => locale.localeId.toLowerCase().startsWith('tr'))
          .firstOrNull;
      await _speech.listen(
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
          if (result.finalResult) _finish();
        },
        onSoundLevelChange: onSoundLevel,
        listenOptions: SpeechListenOptions(
          listenFor: _listenFor,
          pauseFor: _pauseFor,
          localeId: turkish?.localeId,
          partialResults: true,
          listenMode: ListenMode.confirmation,
          cancelOnError: true,
        ),
      );
    } catch (error) {
      debugPrint('Dinleme başlatılamadı: $error');
      _finish();
    }
  }

  /// `notListening` son sonuçtan önce gelebilir; cümlenin sonu kesilmesin diye
  /// son sonuç kısa bir süre beklenir.
  void _onStatus(String status) {
    if (status == SpeechToText.listeningStatus) {
      _sessionStarted = true;
      return;
    }
    // Önceki dinlemeden geç gelen bildirim yeni dinlemeyi bitirmesin.
    if (!_sessionStarted) return;
    if (status == SpeechToText.doneStatus) {
      _finish();
    } else if (status == SpeechToText.notListeningStatus && _onDone != null) {
      _doneTimer?.cancel();
      _doneTimer = Timer(_finalResultWait, _finish);
    }
  }

  void _finish() {
    _doneTimer?.cancel();
    final onDone = _onDone;
    _onDone = null;
    onDone?.call();
  }

  @override
  Future<void> stopListening() async {
    if (_onDone == null) return;
    try {
      await _speech.stop();
    } catch (error) {
      debugPrint('Dinleme durdurulamadı: $error');
      _finish();
    }
  }

  @override
  Future<bool> speak(String text) async {
    final request = ++_speakRequest;
    try {
      var ready = _ttsReady;
      if (ready == null) {
        ready = await _tts.isLanguageAvailable(_language) == true;
        if (ready) await _tts.setSpeechRate(0.5);
        _ttsReady = ready;
      }
      if (!ready) return false;
      await _tts.stop();
      await _configureVoice();
      if (request == _speakRequest) {
        // Başlama bildirimi geç gelir; bitişi bekleyen kaçırmasın.
        _isSpeaking.value = true;
        if (await _tts.speak(text) != 1) _isSpeaking.value = false;
      }
      return true;
    } catch (error) {
      debugPrint('Sesli cevap okunamadı: $error');
      _isSpeaking.value = false;
      return false;
    }
  }

  @override
  Future<void> stopSpeaking() async {
    _speakRequest++;
    _isSpeaking.value = false;
    try {
      await _tts.stop();
    } catch (error) {
      debugPrint('Sesli cevap durdurulamadı: $error');
    }
  }

  @override
  ValueListenable<bool> get isSpeaking => _isSpeaking;

  @override
  Future<List<KulVoiceOption>> turkishVoices() async {
    try {
      final voices = await _tts.getVoices as List<Object?>? ?? const [];
      _voices = [
        for (final voice in voices.whereType<Map<Object?, Object?>>())
          if (voice case {
            'name': final String name,
            'locale': final String locale,
          } when locale.toLowerCase().startsWith('tr'))
            KulVoiceOption(name: name, locale: locale),
      ]..sort((a, b) => a.name.compareTo(b.name));
      return _voices;
    } catch (error) {
      debugPrint('Sesler alınamadı: $error');
      return const [];
    }
  }

  @override
  Future<void> applyVoice({String? name, required double pitch}) async {
    _voiceName = name;
    _pitch = pitch;
    try {
      await _configureVoice();
    } catch (error) {
      debugPrint('Ses ayarı uygulanamadı: $error');
    }
  }

  /// Seçili sesi ve tonu konuşma motoruna verir.
  Future<void> _configureVoice() async {
    // Dili ayarlamak, sesi de o dilin varsayılanına döndürür.
    await _tts.setLanguage(_language);
    final name = _voiceName;
    if (name != null) {
      if (_voices.isEmpty) await turkishVoices();
      final voice = _voices.where((voice) => voice.name == name).firstOrNull;
      if (voice != null) {
        await _tts.setVoice({'name': voice.name, 'locale': voice.locale});
      }
    }
    await _tts.setPitch(_pitch);
  }
}
