import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/name_utils.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/app_role.dart';
import '../../models/kul_voice_mode.dart';
import '../../models/risk_level.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kul_provider.dart';
import '../../providers/kul_voice_mode_controller.dart';
import '../../services/kul_actions.dart';
import '../../services/kul_matcher.dart';
import '../../widgets/kul_mascot.dart';
import 'kul_sound_wave.dart';
import 'kul_voice_rings.dart';
import 'kul_voice_sheet.dart';

/// Kül ile eller serbest sesli konuşma.
class KulVoiceModeScreen extends ConsumerStatefulWidget {
  const KulVoiceModeScreen({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  ConsumerState<KulVoiceModeScreen> createState() => _KulVoiceModeScreenState();
}

class _KulVoiceModeScreenState extends ConsumerState<KulVoiceModeScreen> {
  static const _mascotSize = 220.0;
  static const _glowSize = 320.0;
  static const _topBarHeight = 64.0;

  /// `dispose` içinde `ref` kullanılamaz.
  late final KulVoiceModeController _controller;
  late final AppLifecycleListener _lifecycle;
  bool _opened = false;

  bool get _isFamily => widget.basePath == '/family';

  @override
  void initState() {
    super.initState();
    _controller = ref.read(kulVoiceModeProvider.notifier);
    _lifecycle = AppLifecycleListener(onHide: _controller.pause);
    ref.listenManual(kulAiEnabledProvider, (_, next) {
      final enabled = next.value;
      if (enabled == null) return;
      // Sağlayıcılar ekran kurulurken değiştirilemez.
      scheduleMicrotask(() {
        if (mounted) {
          ref.read(kulChatProvider.notifier).setAiEnabled(enabled);
        }
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.leave();
    super.dispose();
  }

  /// Cevaplar ve profil hazır olunca yazışma ve döngü başlar.
  void _openWhenReady() {
    final answers = ref.watch(kulAnswersProvider);
    final profile = ref.watch(currentProfileProvider);
    if (_opened) return;
    if (!answers.hasValue && !answers.hasError) return;
    if (profile.isLoading && !profile.hasValue) return;
    _opened = true;
    final fullName = profile.value?.fullName;
    final firstName = fullName == null ? null : firstNameOf(fullName);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(kulChatProvider.notifier)
          .start(
            answers: answers.value ?? const [],
            firstName: firstName,
            role:
                ref.read(roleStateProvider).value?.role ??
                (_isFamily ? AppRole.familyViewer : AppRole.user),
          );
      unawaited(_controller.open(firstName: firstName));
    });
  }

  /// Sesli mod kapanır, yazışmaya dönülür.
  void _close() {
    _controller.leave();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('${widget.basePath}/kul');
    }
  }

  /// Sesli mod kapanır, ekran yazışmanın üstüne açılır; geri tuşu yazışmaya
  /// döner.
  void _openAction(String path) {
    _controller.leave();
    final router = GoRouter.of(context);
    if (router.canPop()) router.pop();
    unawaited(router.push(path));
  }

  /// Ses seçilirken mikrofon örnek cümleleri duymasın.
  Future<void> _openVoiceSheet() async {
    final phase = ref.read(kulVoiceModeProvider).phase;
    final wasActive =
        phase != KulVoicePhase.paused &&
        phase != KulVoicePhase.noPermission &&
        phase != KulVoicePhase.unavailable;
    _controller.pause();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const KulVoiceSheet(),
    );
    if (mounted && wasActive) _controller.toggleMic();
  }

  @override
  Widget build(BuildContext context) {
    _openWhenReady();
    final voice = ref.watch(kulVoiceModeProvider);
    ref.listen(kulVoiceModeProvider.select((state) => state.ttsMissing), (
      _,
      missing,
    ) {
      if (!missing) return;
      showAppSnackBar(ScaffoldMessenger.of(context), AppStrings.kulVoiceNoTts);
    });

    final screen = PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _controller.leave();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        // Telefonun teması ne olursa olsun sahne koyudur.
        child: Theme(
          data: AppTheme.dark,
          child: Builder(builder: (context) => _stage(context, voice)),
        ),
      ),
    );

    // Yakınlar çoğunlukla yaşça büyüktür; yazılar en az %15 büyük çizilir.
    return _isFamily
        ? MediaQuery.withClampedTextScaling(minScaleFactor: 1.15, child: screen)
        : screen;
  }

  Widget _stage(BuildContext context, KulVoiceModeState voice) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.voiceStageTop, AppColors.voiceStageBottom],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.maxHeight;
              // Kısa ekranda Kül küçülür, alttaki düğmeler taşmaz.
              final size = math.min(_mascotSize, height * 0.3);
              final top = math.max(0.0, height * 0.38 - size / 2);
              return Column(
                children: [
                  SizedBox(height: _topBarHeight, child: _topBar()),
                  SizedBox(height: math.max(0, top - _topBarHeight)),
                  _mascot(context, voice, size),
                  SizedBox(
                    height: 28,
                    child: voice.phase == KulVoicePhase.speaking
                        ? const KulSoundWave()
                        : null,
                  ),
                  _status(voice.phase),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: height * 0.22),
                        child: voice.phase == KulVoicePhase.noPermission
                            ? _permissionButton(voice)
                            : _captions(voice),
                      ),
                    ),
                  ),
                  _controls(context, voice.phase),
                  const SizedBox(height: 32),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Align(
        alignment: Alignment.centerRight,
        child: IconButton(
          icon: const Icon(Icons.tune),
          tooltip: AppStrings.kulVoiceTitle,
          color: Colors.white.withValues(alpha: 0.8),
          onPressed: _openVoiceSheet,
        ),
      ),
    );
  }

  Widget _mascot(BuildContext context, KulVoiceModeState voice, double size) {
    final phase = voice.phase;
    final mood = switch (phase) {
      KulVoicePhase.starting => KulMood.happy,
      KulVoicePhase.listening => KulMood.calm,
      KulVoicePhase.thinking => KulMood.scan,
      KulVoicePhase.speaking || KulVoicePhase.paused => voice.mood,
      KulVoicePhase.noPermission => KulMood.alert,
      KulVoicePhase.unavailable => KulMood.sleepy,
    };
    final glow = mood == KulMood.alarm
        ? riskLevelColor(context, RiskLevel.high)
        : Theme.of(context).colorScheme.primary;
    final rings =
        phase == KulVoicePhase.listening || phase == KulVoicePhase.thinking;

    return SizedBox(
      width: double.infinity,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _behind(
            Container(
              width: _glowSize,
              height: _glowSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    glow.withValues(alpha: 0.18),
                    glow.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          if (rings)
            _behind(
              KulVoiceRings(
                mascotSize: size,
                level: voice.soundLevel,
                thinking: phase == KulVoicePhase.thinking,
              ),
            ),
          KulMascot(
            mood: mood,
            size: size,
            showHalo: false,
            speaking: phase == KulVoicePhase.speaking,
            waving: phase == KulVoicePhase.starting,
          ),
        ],
      ),
    );
  }

  /// Parıltı ve halkalar Kül'ün alanından taşar; dokunmaları engellemez.
  Widget _behind(Widget child) => IgnorePointer(
    child: OverflowBox(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: child,
    ),
  );

  Widget _status(KulVoicePhase phase) {
    final text = switch (phase) {
      KulVoicePhase.starting => kulFillTemplate(
        AppStrings.kulVoiceStarting,
        firstName: _firstName,
        now: DateTime.now(),
      ),
      KulVoicePhase.listening => AppStrings.kulVoiceListening,
      KulVoicePhase.thinking => AppStrings.kulVoiceThinking,
      KulVoicePhase.speaking => AppStrings.kulVoiceSpeaking,
      KulVoicePhase.paused => AppStrings.kulVoicePaused,
      KulVoicePhase.noPermission => AppStrings.kulVoiceNoPermission,
      KulVoicePhase.unavailable => AppStrings.kulVoiceUnavailable,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          text,
          key: ValueKey(text),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  String? get _firstName {
    final fullName = ref.read(currentProfileProvider).value?.fullName;
    return fullName == null ? null : firstNameOf(fullName);
  }

  Widget _permissionButton(KulVoiceModeState voice) {
    return SingleChildScrollView(
      child: FilledButton(
        onPressed: voice.permissionBlocked
            ? _controller.openSettings
            : _controller.toggleMic,
        child: Text(
          voice.permissionBlocked
              ? AppStrings.kulGoToSettings
              : AppStrings.kulVoiceAllow,
        ),
      ),
    );
  }

  /// Son konuşulanlar; sığmazsa üstten solarak kesilir.
  Widget _captions(KulVoiceModeState voice) {
    final action = voice.replyAction;
    final role = ref.watch(roleStateProvider).value?.role;
    final path = action == null || role == null
        ? null
        : kulActionPath(action, role);

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Colors.transparent, Colors.black],
        stops: [0, math.min(1, 12 / math.max(1, bounds.height))],
      ).createShader(bounds),
      child: SingleChildScrollView(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 0),
        child: Column(
          children: [
            if (voice.heardText.isNotEmpty)
              Text(
                voice.heardText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            if (voice.replyText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                voice.replyText,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
            if (action != null && path != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.arrow_forward),
                label: Text(kulActionLabel(action)),
                onPressed: () => _openAction(path),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, KulVoicePhase phase) {
    final colorScheme = Theme.of(context).colorScheme;
    final faint = Colors.white.withValues(alpha: 0.12);
    final listening = phase == KulVoicePhase.listening;
    final muted =
        phase == KulVoicePhase.paused ||
        phase == KulVoicePhase.noPermission ||
        phase == KulVoicePhase.unavailable;

    Widget side(IconData icon, String tooltip) => IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size(56, 56),
        backgroundColor: faint,
        foregroundColor: Colors.white,
      ),
      onPressed: _close,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        side(Icons.chat_bubble_outline, AppStrings.kulVoiceBackToChat),
        IconButton(
          icon: Icon(muted ? Icons.mic_off : Icons.mic),
          iconSize: 34,
          tooltip: listening
              ? AppStrings.kulVoiceMicStop
              : AppStrings.kulVoiceMicStart,
          style: IconButton.styleFrom(
            fixedSize: const Size(80, 80),
            backgroundColor: listening ? colorScheme.primary : faint,
            foregroundColor: Colors.white,
            disabledBackgroundColor: faint,
          ),
          onPressed: phase == KulVoicePhase.unavailable
              ? null
              : _controller.toggleMic,
        ),
        side(Icons.close, AppStrings.kulVoiceClose),
      ],
    );
  }
}
