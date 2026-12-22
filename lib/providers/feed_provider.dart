import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/rpc_error_mapper.dart';
import '../models/feed_campaign_detail.dart';
import '../models/feed_category.dart';
import '../models/feed_filter.dart';
import '../models/feed_sort.dart';
import '../models/feed_state.dart';
import '../models/verified_match.dart';
import '../repositories/feed_repository.dart';
import 'supabase_provider.dart';

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => FeedRepository(ref.watch(supabaseClientProvider)),
);

final feedCategoriesProvider = FutureProvider.autoDispose<List<FeedCategory>>(
  (ref) => ref.watch(feedRepositoryProvider).fetchCategories(),
  retry: (retryCount, error) => null,
);

class FeedFilterNotifier extends Notifier<FeedFilter> {
  @override
  FeedFilter build() => FeedFilter.initial;

  void _set(FeedFilter next) {
    if (next != state) state = next;
  }

  void setQuery(String raw) => _set(state.withQuery(raw));

  void setCategory(int? id) => _set(state.withCategory(id));

  void setDays(int? days) => _set(state.withDays(days));

  void setSort(FeedSort sort) => _set(state.withSort(sort));
}

final feedFilterProvider =
    NotifierProvider.autoDispose<FeedFilterNotifier, FeedFilter>(
      FeedFilterNotifier.new,
    );

class FeedController extends AsyncNotifier<FeedState> {
  int _generation = 0;

  @override
  Future<FeedState> build() async {
    final filter = ref.watch(feedFilterProvider);
    _generation++;
    final page = await ref
        .read(feedRepositoryProvider)
        .listVerified(filter, offset: 0);
    return appendPage(FeedState.empty, page);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        state.isLoading ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    final generation = _generation;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await ref
          .read(feedRepositoryProvider)
          .listVerified(
            ref.read(feedFilterProvider),
            offset: current.fetchedCount,
          );
      // Bu arada filtre değiştiyse veya liste yenilendiyse sonuç atılır.
      if (generation != _generation) return;
      state = AsyncData(appendPage(current, page));
    } catch (error) {
      if (generation != _generation) return;
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: mapRpcError(error),
        ),
      );
    }
  }
}

final feedControllerProvider =
    AsyncNotifierProvider.autoDispose<FeedController, FeedState>(
      FeedController.new,
      retry: (retryCount, error) => null,
    );

final feedDetailProvider = FutureProvider.autoDispose
    .family<FeedCampaignDetail?, String>(
      (ref, id) => ref.watch(feedRepositoryProvider).fetchDetail(id),
      retry: (retryCount, error) => null,
    );

final recentVerifiedCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(feedRepositoryProvider).countRecentVerified(),
  retry: (retryCount, error) => null,
);

final verifiedMatchProvider = FutureProvider.autoDispose
    .family<VerifiedMatch?, String>(
      (ref, fingerprint) =>
          ref.watch(feedRepositoryProvider).findVerifiedMatch(fingerprint),
      retry: (retryCount, error) => null,
    );
