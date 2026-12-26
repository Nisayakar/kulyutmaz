import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/kul_mascot.dart';

class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(authControllerProvider.notifier).signOut();
    if (!ok) {
      showAppSnackBar(
        messenger,
        errorMessage(ref.read(authControllerProvider).error),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const KulMascot(mood: KulMood.alert, size: 120),
                const SizedBox(height: 16),
                Text(
                  'Hesabın askıya alındı',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Daha fazla bilgi için uygulama yöneticisiyle iletişime geç.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _signOut(context, ref),
                  child: const Text('Çıkış yap'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
