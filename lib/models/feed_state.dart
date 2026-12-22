import '../core/errors/app_exception.dart';
import '../services/feed_params.dart';
import 'feed_campaign.dart';

class FeedState {
  const FeedState({
    required this.items,
    required this.fetchedCount,
    required this.hasMore,
    required this.isLoadingMore,
    this.loadMoreError,
  });

  static const empty = FeedState(
    items: [],
    fetchedCount: 0,
    hasMore: true,
    isLoadingMore: false,
  );

  final List<FeedCampaign> items;

  /// Sunucudan gelen toplam satır sayısı; bir sonraki sayfanın offset değeri.
  final int fetchedCount;
  final bool hasMore;
  final bool isLoadingMore;
  final AppException? loadMoreError;

  FeedState copyWith({
    bool? isLoadingMore,
    AppException? loadMoreError,
    bool clearLoadMoreError = false,
  }) => FeedState(
    items: items,
    fetchedCount: fetchedCount,
    hasMore: hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: clearLoadMoreError
        ? null
        : (loadMoreError ?? this.loadMoreError),
  );
}

FeedState appendPage(
  FeedState current,
  List<FeedCampaign> page, {
  int pageSize = feedPageSize,
}) {
  final known = {for (final item in current.items) item.id};
  return FeedState(
    items: [
      ...current.items,
      for (final item in page)
        if (!known.contains(item.id)) item,
    ],
    fetchedCount: current.fetchedCount + page.length,
    hasMore: page.length == pageSize,
    isLoadingMore: false,
  );
}
