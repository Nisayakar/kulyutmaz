import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/campaign_detail.dart';
import '../models/domain_suggestion.dart';
import '../models/queue_campaign.dart';
import '../models/staff_appeal.dart';
import '../repositories/analyst_repository.dart';
import 'supabase_provider.dart';

final analystRepositoryProvider = Provider<AnalystRepository>(
  (ref) => AnalystRepository(ref.watch(supabaseClientProvider)),
);

final pendingCampaignCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(analystRepositoryProvider).countPendingCampaigns(),
  retry: (retryCount, error) => null,
);

final openAppealCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(analystRepositoryProvider).countOpenAppeals(),
  retry: (retryCount, error) => null,
);

final campaignQueueProvider = FutureProvider.autoDispose<List<QueueCampaign>>(
  (ref) => ref.watch(analystRepositoryProvider).fetchQueue(),
  retry: (retryCount, error) => null,
);

final campaignDetailProvider = FutureProvider.autoDispose
    .family<CampaignDetail?, String>(
      (ref, id) => ref.watch(analystRepositoryProvider).fetchCampaign(id),
      retry: (retryCount, error) => null,
    );

final openAppealsProvider = FutureProvider.autoDispose<List<StaffAppeal>>(
  (ref) => ref.watch(analystRepositoryProvider).fetchOpenAppeals(),
  retry: (retryCount, error) => null,
);

final staffAppealProvider = FutureProvider.autoDispose
    .family<StaffAppeal?, String>(
      (ref, id) => ref.watch(analystRepositoryProvider).fetchAppeal(id),
      retry: (retryCount, error) => null,
    );

final mySuggestionsProvider =
    FutureProvider.autoDispose<List<DomainSuggestion>>(
      (ref) => ref.watch(analystRepositoryProvider).fetchMySuggestions(),
      retry: (retryCount, error) => null,
    );

/// Bir karardan sonra analist ekranlarındaki verileri yeniletir.
void invalidateAnalystData(ProviderContainer container) => container
  ..invalidate(pendingCampaignCountProvider)
  ..invalidate(openAppealCountProvider)
  ..invalidate(campaignQueueProvider)
  ..invalidate(openAppealsProvider)
  ..invalidate(mySuggestionsProvider)
  ..invalidate(campaignDetailProvider)
  ..invalidate(staffAppealProvider);
