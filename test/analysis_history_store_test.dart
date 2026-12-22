import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/services/analysis_history_store.dart';
import 'package:kulyutmaz/services/detection_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_rule_set.dart';

AnalysisRecord record(int id) => AnalysisRecord(
  id: '$id',
  analyzedAt: DateTime(2026, 12, 19),
  source: AnalysisSource.manual,
  text: 'mesaj $id',
  result: const DetectionEngine().analyze('mesaj', buildTestRuleSet()),
);

void main() {
  final store = AnalysisHistoryStore();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('yeni kayıt başa eklenir ve findById bulur', () async {
    await store.add(record(1));
    await store.add(record(2));
    expect((await store.loadAll()).first.id, '2');
    expect((await store.findById('1'))?.text, 'mesaj 1');
    expect(await store.findById('9'), isNull);
  });

  test('en fazla 50 kayıt tutulur', () async {
    for (var i = 1; i <= 51; i++) {
      await store.add(record(i));
    }
    final all = await store.loadAll();
    expect(all.length, 50);
    expect(all.first.id, '51');
    expect(all.last.id, '2');
  });

  test('clear geçmişi boşaltır', () async {
    await store.add(record(1));
    await store.clear();
    expect(await store.loadAll(), isEmpty);
  });

  test('markRecordReported yalnızca eşleşen kaydı işaretler', () {
    final at = DateTime(2026, 12, 20);
    final marked = markRecordReported([record(1), record(2)], '2', at);
    expect([for (final item in marked) item.id], ['1', '2']);
    expect(marked.first.reportedAt, isNull);
    expect(marked.last.reportedAt, at);

    final unknown = markRecordReported([record(1)], '9', at);
    expect(unknown.single.id, '1');
    expect(unknown.single.reportedAt, isNull);

    final again = markRecordReported(marked, '2', DateTime(2027));
    expect(again.last.reportedAt, at);
  });

  test('markReported kalıcı olarak işaretler', () async {
    await store.add(record(1));
    final at = DateTime(2026, 12, 20, 9);
    await store.markReported('1', at);
    expect((await store.findById('1'))?.reportedAt, at);
  });

  test('markRecordAppealed yalnızca eşleşen kaydı işaretler', () {
    final at = DateTime(2026, 12, 20);
    final reported = record(2).withReportedAt(DateTime(2026, 12, 19));
    final marked = markRecordAppealed([record(1), reported], '2', at);
    expect(marked.first.appealedAt, isNull);
    expect(marked.last.appealedAt, at);
    expect(marked.last.reportedAt, DateTime(2026, 12, 19));

    final unknown = markRecordAppealed([record(1)], '9', at);
    expect(unknown.single.appealedAt, isNull);

    final again = markRecordAppealed(marked, '2', DateTime(2027));
    expect(again.last.appealedAt, at);
  });

  test('markAppealed kalıcı olarak işaretler', () async {
    await store.add(record(1));
    final at = DateTime(2026, 12, 20, 9);
    await store.markAppealed('1', at);
    expect((await store.findById('1'))?.appealedAt, at);
  });

  test('bozuk JSON silinir', () async {
    SharedPreferences.setMockInitialValues({'analysis_history': '{bozuk'});
    expect(await store.loadAll(), isEmpty);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('analysis_history'), isFalse);
  });
}
