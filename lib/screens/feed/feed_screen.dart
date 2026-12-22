import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../models/feed_sort.dart';
import '../../models/feed_state.dart';
import '../../providers/feed_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import 'feed_campaign_card.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  static const _searchDelay = Duration(milliseconds: 400);
  static const _loadMoreDistance = 300.0;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreDistance) {
      unawaited(ref.read(feedControllerProvider.notifier).loadMore());
    }
  }

  void _applyQuery(String text) {
    _searchTimer?.cancel();
    ref.read(feedFilterProvider.notifier).setQuery(text);
  }

  void _onSearchChanged(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () => _applyQuery(text));
    setState(() {});
  }

  void _clearSearch() {
    _searchController.clear();
    _applyQuery('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(feedFilterProvider);
    final categories = ref.watch(feedCategoriesProvider).value;
    final notifier = ref.read(feedFilterProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.feedTitle),
        actions: [
          PopupMenuButton<FeedSort>(
            icon: const Icon(Icons.sort),
            tooltip: AppStrings.feedSortTooltip,
            onSelected: notifier.setSort,
            itemBuilder: (context) => [
              for (final sort in FeedSort.values)
                CheckedPopupMenuItem<FeedSort>(
                  value: sort,
                  checked: sort == filter.sort,
                  child: Text(sort.label),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                controller: _searchController,
                maxLength: 100,
                textInputAction: TextInputAction.search,
                onChanged: _onSearchChanged,
                onSubmitted: _applyQuery,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: AppStrings.feedSearchHint,
                  counterText: '',
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: AppStrings.feedClearTooltip,
                          onPressed: _clearSearch,
                        ),
                ),
              ),
            ),
            if (categories != null) ...[
              const SizedBox(height: 8),
              _chipRow([
                ChoiceChip(
                  label: const Text(AppStrings.feedAllCategories),
                  selected: filter.categoryId == null,
                  onSelected: (_) => notifier.setCategory(null),
                ),
                for (final category in categories)
                  ChoiceChip(
                    label: Text(category.name),
                    selected: filter.categoryId == category.id,
                    onSelected: (_) => notifier.setCategory(category.id),
                  ),
              ]),
            ],
            const SizedBox(height: 8),
            _chipRow([
              _daysChip(AppStrings.feedAllTime, null, filter.days),
              _daysChip(AppStrings.feedLast7Days, 7, filter.days),
              _daysChip(AppStrings.feedLast30Days, 30, filter.days),
            ]),
            const SizedBox(height: 8),
            Expanded(child: _results(filter.isFiltered)),
          ],
        ),
      ),
    );
  }

  Widget _daysChip(String label, int? days, int? selectedDays) => ChoiceChip(
    label: Text(label),
    selected: selectedDays == days,
    onSelected: (_) => ref.read(feedFilterProvider.notifier).setDays(days),
  );

  Widget _chipRow(List<Widget> chips) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        for (var i = 0; i < chips.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          chips[i],
        ],
      ],
    ),
  );

  Widget _results(bool isFiltered) {
    final feed = ref.watch(feedControllerProvider);

    return feed.when(
      // Filtre değişince ve "Tekrar dene" sonrası yükleniyor görünür.
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(feedControllerProvider),
      ),
      data: (state) {
        if (state.items.isEmpty) {
          return isFiltered
              ? const EmptyView(
                  message: AppStrings.feedEmptyFiltered,
                  icon: Icons.search_off,
                )
              : const EmptyView(
                  message: AppStrings.feedEmpty,
                  icon: Icons.verified_user_outlined,
                );
        }
        return _list(state);
      },
    );
  }

  Widget _list(FeedState state) {
    final items = state.items;

    return RefreshIndicator(
      onRefresh: () async {
        try {
          final _ = await ref.refresh(feedControllerProvider.future);
        } catch (_) {
          // Hata, ekranın hata durumunda gösterilir.
        }
      },
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == items.length) return _listFooter(state);
          final campaign = items[index];
          return Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
            child: FeedCampaignCard(
              campaign: campaign,
              onTap: () =>
                  context.push('${widget.basePath}/feed/${campaign.id}'),
            ),
          );
        },
      ),
    );
  }

  Widget _listFooter(FeedState state) {
    final error = state.loadMoreError;
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          children: [
            Text(
              errorMessage(error),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.retry),
              onPressed: () => unawaited(
                ref.read(feedControllerProvider.notifier).loadMore(),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox(height: 16);
  }
}
