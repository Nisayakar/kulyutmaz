import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/error_message.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_brand_header.dart';
import '../../widgets/decor_circle.dart';
import '../../widgets/error_view.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_view.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roleState = ref.watch(roleStateProvider);

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -80,
            right: -120,
            child: DecorCircle(size: 360, color: colorScheme.primaryContainer),
          ),
          Positioned(
            top: 260,
            left: -110,
            child: DecorCircle(
              size: 220,
              color: colorScheme.surfaceContainerHigh,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppBrandHeader(mood: KulMood.happy, mascotSize: 150),
                    const SizedBox(height: 32),
                    if (roleState.hasError)
                      ErrorView(
                        message: errorMessage(roleState.error),
                        onRetry: () => ref.invalidate(roleStateProvider),
                      )
                    else
                      const LoadingView(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
