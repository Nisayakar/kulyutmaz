import '../core/utils/text_normalizer.dart';
import 'feed_sort.dart';

class FeedFilter {
  const FeedFilter({
    this.query,
    this.categoryId,
    this.days,
    this.sort = FeedSort.recent,
  });

  static const initial = FeedFilter();

  /// foldText ile sadeleşmiş, 2–100 karakter; yoksa null.
  final String? query;

  /// null = Tümü.
  final int? categoryId;

  /// null = Tüm zamanlar; yalnızca 7 veya 30.
  final int? days;
  final FeedSort sort;

  static String? normalizeQuery(String raw) {
    final folded = foldText(raw);
    if (folded.length < 2) return null;
    if (folded.length > 100) return folded.substring(0, 100).trim();
    return folded;
  }

  /// Sıralama filtre sayılmaz.
  bool get isFiltered => query != null || categoryId != null || days != null;

  FeedFilter withQuery(String raw) => FeedFilter(
    query: normalizeQuery(raw),
    categoryId: categoryId,
    days: days,
    sort: sort,
  );

  FeedFilter withCategory(int? id) =>
      FeedFilter(query: query, categoryId: id, days: days, sort: sort);

  FeedFilter withDays(int? days) =>
      FeedFilter(query: query, categoryId: categoryId, days: days, sort: sort);

  FeedFilter withSort(FeedSort sort) =>
      FeedFilter(query: query, categoryId: categoryId, days: days, sort: sort);

  @override
  bool operator ==(Object other) =>
      other is FeedFilter &&
      other.query == query &&
      other.categoryId == categoryId &&
      other.days == days &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(query, categoryId, days, sort);
}
