import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/family_invite.dart';
import '../models/family_person.dart';
import '../models/join_family_result.dart';
import '../models/received_family_alert.dart';
import '../models/sent_family_alert.dart';
import '../repositories/family_repository.dart';
import '../services/share_service.dart';
import 'analysis_provider.dart';
import 'auth_provider.dart';
import 'sms_protection_provider.dart';
import 'supabase_provider.dart';

final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => FamilyRepository(ref.watch(supabaseClientProvider)),
);

final shareServiceProvider = Provider<ShareService>((ref) => ShareService());

final familyMembersProvider = FutureProvider.autoDispose<List<FamilyPerson>>(
  (ref) => ref.watch(familyRepositoryProvider).listMyFamily(),
  retry: (retryCount, error) => null,
);

final familyInvitesProvider = FutureProvider.autoDispose<List<FamilyInvite>>(
  (ref) => ref.watch(familyRepositoryProvider).fetchInvites(),
  retry: (retryCount, error) => null,
);

final sentFamilyAlertsProvider =
    FutureProvider.autoDispose<List<SentFamilyAlert>>(
      (ref) => ref.watch(familyRepositoryProvider).fetchSentAlerts(),
      retry: (retryCount, error) => null,
    );

final receivedFamilyAlertsProvider =
    FutureProvider.autoDispose<List<ReceivedFamilyAlert>>(
      (ref) => ref.watch(familyRepositoryProvider).fetchReceivedAlerts(),
      retry: (retryCount, error) => null,
    );

final unreadFamilyAlertCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(familyRepositoryProvider).countUnreadAlerts(),
  retry: (retryCount, error) => null,
);

/// Bir yazmadan sonra aile ekranlarındaki verileri yeniletir.
void invalidateFamilyData(ProviderContainer container) => container
  ..invalidate(familyMembersProvider)
  ..invalidate(familyInvitesProvider)
  ..invalidate(sentFamilyAlertsProvider)
  ..invalidate(receivedFamilyAlertsProvider)
  ..invalidate(unreadFamilyAlertCountProvider);

/// Davet kodunu kullanır. Rol değiştiyse cihazdaki veriler de silinir.
Future<JoinFamilyResult> joinFamily(
  ProviderContainer container,
  String code,
) async {
  final result = await container
      .read(familyRepositoryProvider)
      .acceptInvite(code);
  if (result.roleChanged) {
    try {
      await container.read(analysisHistoryStoreProvider).clear();
    } catch (_) {
      // Temizlik hatası katılmanın sonucunu değiştirmez.
    }
    try {
      await container.read(smsSettingsStoreProvider).setEnabled(false);
    } catch (_) {
      // Temizlik hatası katılmanın sonucunu değiştirmez.
    }
    container
      ..invalidate(analysisHistoryProvider)
      ..invalidate(smsProtectionProvider);
  }
  invalidateFamilyData(container);
  // En son: yönlendirici yeni rolü okuyunca aile ana sayfasına geçer.
  if (result.roleChanged) container.invalidate(roleStateProvider);
  return result;
}
