import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/services/analysis_history_store.dart';
import 'package:kulyutmaz/services/rule_set_cache.dart';
import 'package:kulyutmaz/services/sms_processor.dart';
import 'package:kulyutmaz/services/sms_settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/detection_test_set.dart';
import 'helpers/test_rule_set.dart';

class FakeSink implements RiskAlertSink {
  FakeSink({this.fails = false});

  final bool fails;
  int calls = 0;

  @override
  Future<void> showRiskAlert(AnalysisRecord record) async {
    calls++;
    if (fails) throw Exception('bildirim yok');
  }
}

void main() {
  Future<void> prepare({bool enabled = true, bool hasRules = true}) async {
    SharedPreferences.setMockInitialValues({});
    await SmsSettingsStore().setEnabled(enabled);
    if (hasRules) await RuleSetCache().save(buildTestRuleSet());
  }

  Future<List<AnalysisRecord>> history() => AnalysisHistoryStore().loadAll();

  test('koruma kapalıyken işlenmez', () async {
    await prepare(enabled: false);
    final processor = buildSmsProcessor(FakeSink());
    expect(await processor.process(detectionTestSet[0].message), isNull);
    expect(await history(), isEmpty);
  });

  test('kural seti yokken işlenmez', () async {
    await prepare(hasRules: false);
    final processor = buildSmsProcessor(FakeSink());
    expect(await processor.process(detectionTestSet[0].message), isNull);
    expect(await history(), isEmpty);
  });

  test('riskli mesaj kaydedilir ve bir kez bildirilir', () async {
    await prepare();
    final sink = FakeSink();
    final processor = buildSmsProcessor(sink);
    final record = await processor.process(detectionTestSet[0].message);
    expect(record?.result.score, 90);
    expect(record?.source, AnalysisSource.sms);
    expect(sink.calls, 1);
    expect(await history(), hasLength(1));
  });

  test('eşiğin altındaki mesajlar bildirilmez', () async {
    await prepare();
    final sink = FakeSink();
    final processor = buildSmsProcessor(sink);
    final safe = await processor.process(detectionTestSet[23].message);
    final medium = await processor.process(detectionTestSet[8].message);
    expect(safe?.result.score, 0);
    expect(medium?.result.score, 45);
    expect(sink.calls, 0);
    expect(await history(), hasLength(2));
  });

  test('eşik 70 iken 65 puanlık mesaj bildirilmez ama kaydedilir', () async {
    await prepare();
    await SmsSettingsStore().setNotificationThreshold(70);
    final sink = FakeSink();
    final record = await buildSmsProcessor(sink).process(
      'PTT: Kargonuz teslim edilemedi. Bugün son gün, adresinizi '
      'güncelleyin: https://bit.ly/ptt-adres',
    );
    expect(record?.result.score, 65);
    expect(sink.calls, 0);
    expect(await history(), hasLength(1));
  });

  test('eşik 40 iken 45 puanlık mesaj bildirilir', () async {
    await prepare();
    await SmsSettingsStore().setNotificationThreshold(40);
    final sink = FakeSink();
    final record = await buildSmsProcessor(
      sink,
    ).process(detectionTestSet[8].message);
    expect(record?.result.score, 45);
    expect(sink.calls, 1);
  });

  test('boş gövde işlenmez', () async {
    await prepare();
    final processor = buildSmsProcessor(FakeSink());
    expect(await processor.process(null), isNull);
    expect(await processor.process('  '), isNull);
  });

  test('bildirim hatası kaydı engellemez', () async {
    await prepare();
    final processor = buildSmsProcessor(FakeSink(fails: true));
    expect(await processor.process(detectionTestSet[0].message), isNotNull);
  });
}
