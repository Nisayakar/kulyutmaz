import 'package:flutter/material.dart';

import 'kul_chat_panel.dart';

/// Sohbeti alttan açılan panel olarak gösteren sayfa.
class KulSheetPage extends Page<void> {
  const KulSheetPage({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  Route<void> createRoute(BuildContext context) {
    return ModalBottomSheetRoute<void>(
      settings: this,
      builder: (_) => KulChatPanel(basePath: basePath),
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: Navigator.of(context).context,
      ),
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      // Kül panelin üst kenarından taşar.
      clipBehavior: Clip.none,
      modalBarrierColor: Colors.black.withValues(alpha: 0.4),
      enableDrag: true,
    );
  }
}
