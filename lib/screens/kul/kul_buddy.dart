import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/motion.dart';
import '../../core/utils/name_utils.dart';
import '../../models/kul_buddy_position.dart';
import '../../providers/auth_provider.dart';
import '../../providers/family_provider.dart';
import '../../providers/kul_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/sms_protection_provider.dart';
import '../../services/kul_matcher.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/user_bottom_nav.dart';

/// Ana sayfanın köşesinde duran, sürüklenebilen Kül. Dokununca sohbet açılır.
class KulBuddy extends ConsumerStatefulWidget {
  const KulBuddy({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  /// Kül, uygulama açık kaldığı sürece bir kez selam verir.
  static bool _greeted = false;

  @visibleForTesting
  static void debugResetGreeting() => _greeted = false;

  @override
  ConsumerState<KulBuddy> createState() => _KulBuddyState();
}

class _KulBuddyState extends ConsumerState<KulBuddy> {
  static const _size = 76.0;
  static const _margin = 12.0;
  static const _topSpace = 80.0;
  static const _bubbleMaxWidth = 220.0;
  static const _initialPosition = KulBuddyPosition(onLeft: false, ratio: 1);

  /// Ayar okunana kadar null; Kül önce başka yerde görünüp sıçramasın.
  KulBuddyPosition? _position;

  /// Sürüklenirken Kül'ün sol üst köşesi.
  Offset? _drag;
  bool _snapping = false;
  bool _pressed = false;
  bool _chatOpen = false;
  bool _covered = false;
  bool _waving = false;
  bool _greeting = false;
  bool _bubbleVisible = false;
  bool _bubbleMounted = false;

  Timer? _greetTimer;
  Timer? _bubbleTimer;
  Timer? _pressTimer;

  bool get _isFamily => widget.basePath == '/family';

  @override
  void initState() {
    super.initState();
    unawaited(_loadPosition());
    if (!KulBuddy._greeted) {
      _greetTimer = Timer(const Duration(milliseconds: 900), _greet);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sohbet paneli kapanınca ifade eski hâline döner.
    if (!(ModalRoute.isCurrentOf(context) ?? true)) {
      _covered = true;
    } else if (_covered) {
      _covered = false;
      _chatOpen = false;
    }
  }

  @override
  void dispose() {
    _greetTimer?.cancel();
    _bubbleTimer?.cancel();
    _pressTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadPosition() async {
    KulBuddyPosition? saved;
    try {
      saved = await ref.read(appSettingsStoreProvider).kulBuddyPosition();
    } catch (_) {
      // Okunamazsa ilk konum kullanılır.
    }
    if (mounted) setState(() => _position = saved ?? _initialPosition);
  }

  void _greet() {
    KulBuddy._greeted = true;
    setState(() {
      _greeting = true;
      _waving = true;
      _bubbleVisible = true;
      _bubbleMounted = true;
    });
    _bubbleTimer = Timer(const Duration(seconds: 6), _hideBubble);
  }

  /// Balon solarak kaybolur.
  void _hideBubble() {
    _bubbleTimer?.cancel();
    setState(() {
      _greeting = false;
      _bubbleVisible = false;
      if (!Motion.enabled(context)) _bubbleMounted = false;
    });
  }

  void _removeBubble() {
    _bubbleTimer?.cancel();
    _greeting = false;
    _bubbleVisible = false;
    _bubbleMounted = false;
  }

  void _open() {
    _greetTimer?.cancel();
    _pressTimer?.cancel();
    setState(() {
      _removeBubble();
      _chatOpen = true;
      _pressed = Motion.enabled(context);
    });
    if (_pressed) {
      _pressTimer = Timer(const Duration(milliseconds: 120), () {
        setState(() => _pressed = false);
      });
    }
    unawaited(context.push('${widget.basePath}/kul'));
  }

  void _endDrag(Size area, double minTop, double maxTop) {
    final drag = _drag;
    if (drag == null) return;
    final range = maxTop - minTop;
    final position = KulBuddyPosition(
      onLeft: drag.dx + _size / 2 < area.width / 2,
      ratio: range <= 0 ? 1 : ((drag.dy - minTop) / range).clamp(0.0, 1.0),
    );
    setState(() {
      _drag = null;
      _position = position;
      _snapping = Motion.enabled(context);
    });
    unawaited(ref.read(appSettingsStoreProvider).setKulBuddyPosition(position));
  }

  KulMood _mood() {
    // Sağlayıcılar her durumda izlenir ki veri hazır olsun.
    final KulMood idle;
    if (_isFamily) {
      final unread = ref.watch(unreadFamilyAlertCountProvider);
      final hasUnread = !unread.hasError && (unread.value ?? 0) > 0;
      idle = hasUnread ? KulMood.alert : KulMood.calm;
    } else {
      final protected = ref.watch(smsProtectionProvider).value ?? false;
      idle = protected ? KulMood.calm : KulMood.sleepy;
    }
    return _greeting || _chatOpen ? KulMood.happy : idle;
  }

  @override
  Widget build(BuildContext context) {
    // Cevaplar sohbet açılmadan indirilip önbelleğe yazılır. Hata olursa ana
    // sayfada bir şey gösterilmez.
    ref.watch(kulAnswersProvider);
    final mood = _mood();
    final position = _position;
    if (position == null) return const SizedBox.shrink();

    final padding = MediaQuery.viewPaddingOf(context);
    final bottomOffset = _isFamily
        ? padding.bottom + 20
        : UserBottomNav.contentSpace(context) - 24;

    return LayoutBuilder(
      builder: (context, constraints) {
        final area = constraints.biggest;
        final minTop = padding.top + _topSpace;
        final initialTop = area.height - bottomOffset - _size;
        final maxTop = initialTop < minTop ? minTop : initialTop;
        final right = area.width - _size - _margin;

        final drag = _drag;
        final left = drag?.dx ?? (position.onLeft ? _margin : right);
        final top = drag?.dy ?? minTop + (maxTop - minTop) * position.ratio;
        final onLeft = left + _size / 2 < area.width / 2;

        return Stack(
          children: [
            AnimatedPositioned(
              duration: _snapping && drag == null
                  ? const Duration(milliseconds: 280)
                  : Duration.zero,
              curve: Curves.easeOutBack,
              onEnd: () => _snapping = false,
              left: left,
              top: top,
              width: _size,
              height: _size,
              child: _character(
                mood,
                onPanStart: (_) => setState(() {
                  _removeBubble();
                  _greetTimer?.cancel();
                  _snapping = false;
                  _drag = Offset(left, top);
                }),
                onPanUpdate: (details) {
                  final current = _drag;
                  if (current == null) return;
                  final next = current + details.delta;
                  setState(() {
                    _drag = Offset(
                      next.dx.clamp(0.0, area.width - _size),
                      next.dy.clamp(minTop, maxTop),
                    );
                  });
                },
                onPanDone: () => _endDrag(area, minTop, maxTop),
              ),
            ),
            if (_bubbleMounted)
              Positioned(
                // Kül'ün göğüs hizasında, ekranın ortasına doğru.
                left: onLeft ? left + _size : null,
                right: onLeft ? null : area.width - left,
                bottom: area.height - top - 60,
                child: _bubble(onLeft),
              ),
          ],
        );
      },
    );
  }

  Widget _character(
    KulMood mood, {
    required GestureDragStartCallback onPanStart,
    required GestureDragUpdateCallback onPanUpdate,
    required VoidCallback onPanDone,
  }) {
    final dragging = _drag != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = _pressed
        ? 0.9
        : dragging
        ? 1.08
        : 1.0;

    return Semantics(
      button: true,
      label: AppStrings.kulBuddyLabel,
      onTap: _open,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onTap: _open,
        onPanStart: onPanStart,
        onPanUpdate: onPanUpdate,
        onPanEnd: (_) => onPanDone(),
        onPanCancel: onPanDone,
        child: AnimatedScale(
          scale: scale,
          duration: Motion.enabled(context)
              ? const Duration(milliseconds: 120)
              : Duration.zero,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Gölge, Kül süzülürken yerinde kalır.
              Positioned(
                left: (_size - 44) / 2,
                bottom: 0,
                width: 44,
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(
                      Radius.elliptical(22, 4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.35 : 0.12,
                        ),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              // Sürüklenirken süzülme durur.
              TickerMode(
                enabled: !dragging,
                child: KulMascot(
                  mood: mood,
                  size: _size,
                  showHalo: false,
                  waving: _waving,
                  onWaveEnd: () => setState(() => _waving = false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bubble(bool onLeft) {
    final theme = Theme.of(context);
    final fullName = ref.watch(currentProfileProvider).value?.fullName;
    final text = kulFillTemplate(
      AppStrings.kulBuddyGreeting,
      firstName: fullName == null ? null : firstNameOf(fullName),
      now: DateTime.now(),
    );
    final width = MediaQuery.sizeOf(context).width - _size - 2 * _margin;

    return AnimatedOpacity(
      opacity: _bubbleVisible ? 1 : 0,
      duration: Motion.enabled(context)
          ? const Duration(milliseconds: 250)
          : Duration.zero,
      onEnd: () {
        if (!_bubbleVisible) setState(() => _bubbleMounted = false);
      },
      child: GestureDetector(
        onTap: _open,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: width.clamp(0.0, _bubbleMaxWidth),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: kulBubbleDecoration(theme, tailLeft: onLeft),
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
