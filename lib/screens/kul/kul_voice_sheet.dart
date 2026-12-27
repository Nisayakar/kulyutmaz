import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/kul_provider.dart';
import '../../services/app_settings_store.dart';
import '../../services/kul_voice.dart';

/// Kül'ün sesi: Türkçe seslerin dinlenip seçildiği panel.
class KulVoiceSheet extends ConsumerStatefulWidget {
  const KulVoiceSheet({super.key});

  @override
  ConsumerState<KulVoiceSheet> createState() => _KulVoiceSheetState();
}

class _KulVoiceSheetState extends ConsumerState<KulVoiceSheet> {
  /// Radyo grubunda "varsayılan ses" değeri.
  static const _defaultValue = '';

  late final Future<List<KulVoiceOption>> _voices = ref
      .read(kulVoiceProvider)
      .turkishVoices();

  /// Kaydırıcı sürüklenirken gösterilen ton.
  double? _draggedPitch;

  KulVoiceSettings get _settings =>
      ref.read(kulVoiceSettingsProvider).value ??
      (name: null, pitch: AppSettingsStore.defaultVoicePitch);

  Future<void> _save({required String? name, required double pitch}) =>
      ref.read(kulVoiceSettingsProvider.notifier).set(name: name, pitch: pitch);

  /// Örnek cümle verilen sesle okunur, ardından kayıtlı ses geri yüklenir.
  Future<void> _preview(String? name, double pitch) async {
    final voice = ref.read(kulVoiceProvider);
    final settings = ref.read(kulVoiceSettingsProvider.notifier);
    await voice.applyVoice(name: name, pitch: pitch);
    await voice.speak(AppStrings.kulVoiceSample);
    settings.reapply();
  }

  Future<void> _changePitch(double pitch) async {
    final name = _settings.name;
    await _save(name: name, pitch: pitch);
    if (!mounted) return;
    setState(() => _draggedPitch = null);
    await _preview(name, pitch);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final settings = ref.watch(kulVoiceSettingsProvider).value ?? _settings;
    final pitch = _draggedPitch ?? settings.pitch;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.kulVoiceTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(AppStrings.kulVoiceSubtitle, style: textTheme.bodySmall),
            const SizedBox(height: 12),
            FutureBuilder<List<KulVoiceOption>>(
              future: _voices,
              builder: (context, snapshot) {
                final voices = snapshot.data;
                if (voices == null) return const LinearProgressIndicator();
                if (voices.isEmpty) {
                  return const Text(AppStrings.kulVoiceNone);
                }
                return _voiceList(voices, settings);
              },
            ),
            const SizedBox(height: 16),
            Text(AppStrings.kulVoicePitch, style: textTheme.titleMedium),
            Row(
              children: [
                const Text(AppStrings.kulVoiceDeep),
                Expanded(
                  child: Slider(
                    value: pitch,
                    min: AppSettingsStore.minVoicePitch,
                    max: AppSettingsStore.maxVoicePitch,
                    divisions: 12,
                    onChanged: (value) => setState(() => _draggedPitch = value),
                    onChangeEnd: (value) => unawaited(_changePitch(value)),
                  ),
                ),
                const Text(AppStrings.kulVoiceHigh),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => unawaited(
                  _save(name: null, pitch: AppSettingsStore.defaultVoicePitch),
                ),
                child: const Text(AppStrings.kulVoiceReset),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _voiceList(List<KulVoiceOption> voices, KulVoiceSettings settings) {
    return RadioGroup<String>(
      groupValue: settings.name ?? _defaultValue,
      onChanged: (value) => unawaited(
        _save(
          name: value == _defaultValue ? null : value,
          pitch: _settings.pitch,
        ),
      ),
      child: Column(
        children: [
          const RadioListTile<String>(
            value: _defaultValue,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(AppStrings.kulVoiceDefault),
          ),
          for (final (index, voice) in voices.indexed)
            RadioListTile<String>(
              value: voice.name,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(AppStrings.kulVoiceItem(index + 1)),
              subtitle: Text(
                voice.needsNetwork
                    ? '${voice.name} · ${AppStrings.kulVoiceNeedsNetwork}'
                    : voice.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              secondary: IconButton(
                icon: const Icon(Icons.play_arrow_rounded),
                tooltip: AppStrings.kulVoicePreview,
                onPressed: () =>
                    unawaited(_preview(voice.name, _settings.pitch)),
              ),
            ),
        ],
      ),
    );
  }
}
