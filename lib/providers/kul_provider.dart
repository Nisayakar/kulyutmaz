import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/kul_answer.dart';
import '../models/kul_chat.dart';
import '../repositories/kul_ai_repository.dart';
import '../repositories/kul_answer_repository.dart';
import '../services/kul_ai_service.dart';
import '../services/kul_answer_cache.dart';
import '../services/kul_matcher.dart';
import '../services/kul_voice.dart';
import 'kul_chat_controller.dart';
import 'settings_provider.dart';
import 'sms_protection_provider.dart';
import 'supabase_provider.dart';

final kulAnswerRepositoryProvider = Provider<KulAnswerRepository>(
  (ref) => KulAnswerRepository(ref.watch(supabaseClientProvider)),
);

final kulAnswerCacheProvider = Provider<KulAnswerCache>(
  (ref) => KulAnswerCache(),
);

final kulMatcherProvider = Provider<KulMatcher>((ref) => const KulMatcher());

final kulAiProvider = Provider<KulAi>(
  (ref) => SupabaseKulAi(ref.watch(supabaseClientProvider)),
);

/// İnternet yokken son indirilen cevaplar döner. Ana sayfadaki Kül izlediği
/// için liste sohbet açılmadan önce indirilir.
final kulAnswersProvider = FutureProvider.autoDispose<List<KulAnswer>>((
  ref,
) async {
  final repository = ref.watch(kulAnswerRepositoryProvider);
  final cache = ref.watch(kulAnswerCacheProvider);
  try {
    final answers = await repository.fetchActive();
    await cache.save(answers);
    return answers;
  } catch (_) {
    final cached = await cache.load();
    if (cached != null) return cached;
    rethrow;
  }
}, retry: (retryCount, error) => null);

final adminKulAnswersProvider = FutureProvider.autoDispose<List<KulAnswer>>(
  (ref) => ref.watch(kulAnswerRepositoryProvider).fetchAll(),
  retry: (retryCount, error) => null,
);

final adminKulAnswerProvider = FutureProvider.autoDispose
    .family<KulAnswer?, int>(
      (ref, id) => ref.watch(kulAnswerRepositoryProvider).fetchById(id),
      retry: (retryCount, error) => null,
    );

final kulChatProvider =
    NotifierProvider.autoDispose<KulChatController, KulChatState>(
      KulChatController.new,
    );

final kulVoiceProvider = Provider<KulVoice>(
  (ref) => DeviceKulVoice(ref.watch(permissionServiceProvider)),
);

/// `name` null ise telefonun varsayılan sesi.
typedef KulVoiceSettings = ({String? name, double pitch});

class KulVoiceSettingsNotifier extends AsyncNotifier<KulVoiceSettings> {
  @override
  Future<KulVoiceSettings> build() async {
    final store = ref.watch(appSettingsStoreProvider);
    final settings = (
      name: await store.kulVoiceName(),
      pitch: await store.kulVoicePitch(),
    );
    _apply(settings);
    return settings;
  }

  Future<void> set({required String? name, required double pitch}) async {
    final settings = (name: name, pitch: pitch);
    state = AsyncData(settings);
    _apply(settings);
    final store = ref.read(appSettingsStoreProvider);
    await store.setKulVoiceName(name);
    await store.setKulVoicePitch(pitch);
  }

  /// Örnek dinletildikten sonra kayıtlı ses geri yüklenir.
  void reapply() {
    final settings = state.value;
    if (settings != null) _apply(settings);
  }

  void _apply(KulVoiceSettings settings) => unawaited(
    ref
        .read(kulVoiceProvider)
        .applyVoice(name: settings.name, pitch: settings.pitch),
  );
}

final kulVoiceSettingsProvider =
    AsyncNotifierProvider<KulVoiceSettingsNotifier, KulVoiceSettings>(
      KulVoiceSettingsNotifier.new,
    );

class KulAiEnabledNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(appSettingsStoreProvider).kulAiEnabled();

  Future<void> set(bool value) async {
    state = AsyncData(value);
    await ref.read(appSettingsStoreProvider).setKulAiEnabled(value);
  }
}

final kulAiEnabledProvider = AsyncNotifierProvider<KulAiEnabledNotifier, bool>(
  KulAiEnabledNotifier.new,
);
