import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/network_error.dart';
import '../models/game_deck.dart';
import '../models/game_fake_domain.dart';
import '../models/game_state.dart';
import '../repositories/game_repository.dart';
import '../services/game_fakes_cache.dart';
import '../services/game_score_store.dart';
import 'game_controller.dart';
import 'rule_set_provider.dart';
import 'supabase_provider.dart';

final gameRepositoryProvider = Provider<GameRepository>(
  (ref) => GameRepository(ref.watch(supabaseClientProvider)),
);

final gameFakesCacheProvider = Provider<GameFakesCache>(
  (ref) => GameFakesCache(),
);

final gameScoreStoreProvider = Provider<GameScoreStore>(
  (ref) => GameScoreStore(),
);

/// Testlerde tohumlu değerle değiştirilir.
final gameRandomProvider = Provider<Random>((ref) => Random());

/// İnternet yokken son indirilen liste döner.
final gameFakesProvider = FutureProvider.autoDispose<List<GameFakeDomain>>((
  ref,
) async {
  final repository = ref.watch(gameRepositoryProvider);
  final cache = ref.watch(gameFakesCacheProvider);
  try {
    final fakes = await repository.fetchActiveFakes();
    await cache.save(fakes);
    return fakes;
  } catch (error) {
    if (!isNetworkError(error)) rethrow;
    final cached = await cache.load();
    if (cached == null || cached.isEmpty) rethrow;
    return cached;
  }
}, retry: (retryCount, error) => null);

final gameDeckProvider = FutureProvider.autoDispose<GameDeck>((ref) async {
  final fakes = ref.watch(gameFakesProvider.future);
  final ruleSet = ref.watch(ruleSetProvider.future);
  final (fakeList, rules) = await (fakes, ruleSet).wait;
  return GameDeck.from(rules, fakeList);
}, retry: (retryCount, error) => null);

final gameBestScoreProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(gameScoreStoreProvider).bestScore(),
  retry: (retryCount, error) => null,
);

final gameControllerProvider =
    NotifierProvider.autoDispose<GameController, GameState>(GameController.new);

final adminGameFakesProvider = FutureProvider.autoDispose<List<GameFakeDomain>>(
  (ref) => ref.watch(gameRepositoryProvider).fetchAllFakes(),
  retry: (retryCount, error) => null,
);

final adminGameFakeProvider = FutureProvider.autoDispose
    .family<GameFakeDomain?, int>(
      (ref, id) => ref.watch(gameRepositoryProvider).fetchFake(id),
      retry: (retryCount, error) => null,
    );
