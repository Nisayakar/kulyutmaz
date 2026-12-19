import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/providers/analysis_provider.dart';

void main() {
  test('take değeri bir kez döndürür', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final pending = container.read(pendingResultIdProvider.notifier);
    pending.set('1');
    expect(pending.take(), '1');
    expect(pending.take(), isNull);
  });
}
