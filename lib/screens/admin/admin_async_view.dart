import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/error_message.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

/// Admin ekranlarında verinin yükleniyor, hata ve veri durumlarını gösterir.
class AdminAsyncView<T> extends ConsumerWidget {
  const AdminAsyncView({
    super.key,
    required this.provider,
    required this.builder,
  });

  final FutureProvider<T> provider;

  /// `onRefresh`, aşağı çekerek yenileme için kullanılır.
  final Widget Function(T data, Future<void> Function() onRefresh) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(provider);

    Future<void> refresh() async {
      try {
        final _ = await ref.refresh(provider.future);
      } catch (_) {
        // Hata, ekranın hata durumunda gösterilir.
      }
    }

    return value.when(
      // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
      skipLoadingOnRefresh: !value.hasError,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(provider),
      ),
      data: (data) => builder(data, refresh),
    );
  }
}
