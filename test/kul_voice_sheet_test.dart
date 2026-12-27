import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/providers/kul_provider.dart';
import 'package:kulyutmaz/screens/kul/kul_voice_sheet.dart';
import 'package:kulyutmaz/services/kul_voice.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_kul_voice.dart';

const _voices = [
  KulVoiceOption(name: 'tr-tr-x-ama-local', locale: 'tr-TR'),
  KulVoiceOption(name: 'tr-tr-x-efu-network', locale: 'tr-TR'),
];

const _sample = 'Merhaba, ben Kül. Dolandırıcılara karşı seninle nöbetteyim.';

Future<FakeKulVoice> _pump(
  WidgetTester tester, {
  List<KulVoiceOption> voices = _voices,
  Map<String, Object> preferences = const {},
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final voice = FakeKulVoice(voices: voices);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [kulVoiceProvider.overrideWithValue(voice)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: KulVoiceSheet()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return voice;
}

void main() {
  testWidgets('varsayılan ses ve telefondaki sesler listelenir', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Telefonun varsayılan sesi'), findsOneWidget);
    expect(find.text('Ses 1'), findsOneWidget);
    expect(find.text('Ses 2'), findsOneWidget);
    expect(find.text('tr-tr-x-efu-network · internet gerekir'), findsOneWidget);
  });

  testWidgets('seçim kaydedilir ve uygulanır', (tester) async {
    final voice = await _pump(tester);

    await tester.tap(find.text('Ses 2'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('kul_voice_name'), 'tr-tr-x-efu-network');
    expect(voice.voiceName, 'tr-tr-x-efu-network');
  });

  testWidgets('Dinle örneği o sesle okur, seçim değişmez', (tester) async {
    final voice = await _pump(tester);

    await tester.tap(find.byTooltip('Dinle').first);
    await tester.pumpAndSettle();

    expect(voice.spoken, [_sample]);
    expect(voice.spokenVoices, ['tr-tr-x-ama-local']);
    // Kayıtlı (varsayılan) ses geri yüklenir.
    expect(voice.voiceName, isNull);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('kul_voice_name'), isNull);
  });

  testWidgets('ton bırakılınca kaydedilir ve örnek okunur', (tester) async {
    final voice = await _pump(tester);

    await tester.drag(find.byType(Slider), const Offset(-400, 0));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getDouble('kul_voice_pitch'), closeTo(0.7, 0.001));
    expect(voice.spoken, [_sample]);
  });

  testWidgets('liste boşken uyarı metni', (tester) async {
    await _pump(tester, voices: const []);

    expect(
      find.textContaining('Telefonunda Türkçe ses bulunamadı.'),
      findsOneWidget,
    );
  });

  testWidgets('Varsayılana dön ses ve tonu sıfırlar', (tester) async {
    final voice = await _pump(
      tester,
      preferences: {
        'kul_voice_name': 'tr-tr-x-ama-local',
        'kul_voice_pitch': 0.8,
      },
    );

    await tester.tap(find.text('Varsayılana dön'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('kul_voice_name'), isNull);
    expect(preferences.getDouble('kul_voice_pitch'), 0.95);
    expect(voice.voiceName, isNull);
    expect(voice.pitch, 0.95);
  });

  testWidgets('başlık Kül\'ün sesi, akıllı cevaplar anahtarı yoktur', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Kül\'ün sesi'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text('Akıllı cevaplar'), findsNothing);
  });
}
