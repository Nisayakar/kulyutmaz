import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/rule_set.dart';
import '../repositories/rule_set_repository.dart';
import '../services/detection_engine.dart';
import '../services/rule_set_cache.dart';
import 'supabase_provider.dart';

final ruleSetRepositoryProvider = Provider<RuleSetRepository>(
  (ref) => RuleSetRepository(ref.watch(supabaseClientProvider)),
);

final ruleSetCacheProvider = Provider<RuleSetCache>((ref) => RuleSetCache());

final detectionEngineProvider = Provider<DetectionEngine>(
  (ref) => const DetectionEngine(),
);

class RuleSetNotifier extends AsyncNotifier<RuleSet> {
  @override
  Future<RuleSet> build() async {
    final cache = ref.watch(ruleSetCacheProvider);
    final repository = ref.watch(ruleSetRepositoryProvider);

    final cached = await cache.load();
    try {
      final latest = await repository.fetchLatestVersion();
      if (cached != null && cached.version == latest) return cached;
      final fresh = await repository.fetchRuleSet();
      await cache.save(fresh);
      return fresh;
    } catch (_) {
      // İnternet yokken son indirilen kural seti kullanılır.
      if (cached != null) return cached;
      rethrow;
    }
  }
}

final ruleSetProvider = AsyncNotifierProvider<RuleSetNotifier, RuleSet>(
  RuleSetNotifier.new,
  retry: (retryCount, error) => null,
);
