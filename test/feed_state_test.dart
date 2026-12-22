import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/models/feed_campaign.dart';
import 'package:kulyutmaz/models/feed_state.dart';

List<FeedCampaign> _page(int start, int count) => [
  for (var i = start; i < start + count; i++)
    FeedCampaign(
      id: 'c$i',
      primaryDomain: null,
      brandName: null,
      categoryId: null,
      categoryName: null,
      verifiedBy: 'community',
      uniqueReporterCount: 3,
      avgRiskScore: 90,
      lastSeenAt: DateTime(2026, 12, 20),
      verifiedAt: null,
      sampleText: null,
    ),
];

void main() {
  test('tam sayfa ve ardından kısa sayfa', () {
    final first = appendPage(FeedState.empty, _page(0, 20));
    expect(first.items.length, 20);
    expect(first.fetchedCount, 20);
    expect(first.hasMore, isTrue);

    final second = appendPage(first, _page(20, 5));
    expect(second.items.length, 25);
    expect(second.fetchedCount, 25);
    expect(second.hasMore, isFalse);
  });

  test('tekrar eden id eklenmez ama fetchedCount artar', () {
    final first = appendPage(FeedState.empty, _page(0, 20));
    final second = appendPage(first, _page(18, 20));
    expect(second.items.length, 38);
    expect(second.fetchedCount, 40);
    expect(second.items.map((c) => c.id).toSet().length, 38);
  });

  test('yükleniyor ve hata durumu temizlenir', () {
    final loading = appendPage(
      FeedState.empty,
      _page(0, 20),
    ).copyWith(isLoadingMore: true, loadMoreError: const AppException('x'));
    expect(loading.isLoadingMore, isTrue);
    expect(loading.loadMoreError, isNotNull);

    final next = appendPage(loading, _page(20, 20));
    expect(next.isLoadingMore, isFalse);
    expect(next.loadMoreError, isNull);
  });

  test('copyWith hatayı temizleyebilir', () {
    final state = FeedState.empty.copyWith(
      loadMoreError: const AppException('x'),
    );
    expect(state.copyWith(clearLoadMoreError: true).loadMoreError, isNull);
    expect(state.copyWith(isLoadingMore: true).loadMoreError, isNotNull);
  });

  test('boş sayfa', () {
    final state = appendPage(FeedState.empty, const []);
    expect(state.items, isEmpty);
    expect(state.hasMore, isFalse);
  });
}
