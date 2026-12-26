import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/analysis_provider.dart';

/// Alt menüyle açılan sekme yığındaki tek ekran olduğunda ana sayfanın
/// yokluğunu telafi eder: geri tuşu ana sayfaya döner, paylaşılan metin ve
/// bildirim dokunuşu ana sayfaya geçilerek karşılanır.
class UserTabGuard extends ConsumerStatefulWidget {
  const UserTabGuard({super.key, required this.onLeave, required this.child});

  /// Ana sayfaya geçer.
  final VoidCallback onLeave;
  final Widget child;

  @override
  ConsumerState<UserTabGuard> createState() => _UserTabGuardState();
}

class _UserTabGuardState extends ConsumerState<UserTabGuard> {
  final _subscriptions = <ProviderSubscription<String?>>[];

  @override
  void initState() {
    super.initState();
    // Üstte başka ekran varken de dinlenmesi için `ref.listen` kullanılmaz.
    final container = ProviderScope.containerOf(context, listen: false);
    for (final provider in [
      pendingSharedTextProvider,
      pendingResultIdProvider,
    ]) {
      _subscriptions.add(
        container.listen(provider, (_, value) {
          if (value != null) scheduleMicrotask(_leaveIfRoot);
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }

  bool get _isRoot => ModalRoute.of(context)?.isFirst ?? false;

  void _leaveIfRoot() {
    // Ana sayfa yığındaysa bekleyen işi kendisi karşılar.
    if (mounted && _isRoot && GoRouter.maybeOf(context) != null) {
      widget.onLeave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRoot = ModalRoute.isFirstOf(context) ?? false;

    return PopScope(
      canPop: !isRoot,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onLeave();
      },
      child: widget.child,
    );
  }
}
