import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/game_colors.dart';
import '../../core/theme/motion.dart';
import '../../core/utils/error_message.dart';
import '../../models/game_deck.dart';
import '../../models/game_state.dart';
import '../../providers/game_provider.dart';
import '../../providers/rule_set_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_view.dart';
import 'game_domain_chip.dart';
import 'game_explanation_card.dart';
import 'game_hud.dart';
import 'game_kul.dart';
import 'game_magnifier_button.dart';
import 'game_result_layer.dart';
import 'game_stars.dart';
import 'game_start_layer.dart';
import 'night_scene_painter.dart';

/// Yakalanan adresin yerinde beliren `+10`.
typedef _Effect = ({int key, Offset position});

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onTick);
  Duration _lastTick = Duration.zero;
  final _effects = <_Effect>[];
  bool _prepared = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker;
    // Ticker yalnızca oynanırken çalışır (pil).
    ref.listenManual(
      gameControllerProvider.select((state) => state.phase),
      (_, phase) => _syncTicker(phase),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      unawaited(_pause());
    }
  }

  void _syncTicker(GamePhase phase) {
    if (phase == GamePhase.playing) {
      if (_ticker.isActive) return;
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _lastTick;
    _lastTick = elapsed;
    ref.read(gameControllerProvider.notifier).tick(dt);
  }

  /// Deste ve en iyi puan ilk geldiğinde motoru bir kez hazırlar.
  void _prepare(GameDeck deck, int bestScore) {
    if (_prepared) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _prepared) return;
      ref.read(gameControllerProvider.notifier).prepare(deck, bestScore);
      setState(() => _prepared = true);
    });
  }

  void _start() {
    unawaited(HapticFeedback.lightImpact());
    setState(_effects.clear);
    ref.read(gameControllerProvider.notifier).start();
  }

  void _exit() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.basePath);
    }
  }

  void _handleBack() {
    if (ref.read(gameControllerProvider).phase == GamePhase.playing) {
      unawaited(_pause());
    } else {
      _exit();
    }
  }

  /// Oynanıyorsa duraklatır ve pencereyi açar.
  Future<void> _pause() async {
    if (ref.read(gameControllerProvider).phase != GamePhase.playing) return;
    final controller = ref.read(gameControllerProvider.notifier)..pause();
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Theme(
        data: AppTheme.dark,
        child: AlertDialog(
          backgroundColor: GameColors.skyline,
          title: const Text(AppStrings.gamePauseTitle),
          content: const Text(AppStrings.gamePauseMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppStrings.gameExit),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.gameResume),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (leave == true) {
      _exit();
    } else {
      controller.resume();
    }
  }

  void _tap(FallingDomain item, Offset position) {
    unawaited(
      item.isFake
          ? HapticFeedback.lightImpact()
          : HapticFeedback.mediumImpact(),
    );
    if (item.isFake) {
      _effects.add((key: item.key, position: position));
    }
    ref.read(gameControllerProvider.notifier).tap(item.key);
  }

  @override
  Widget build(BuildContext context) {
    final deck = ref.watch(gameDeckProvider);
    final best = ref.watch(gameBestScoreProvider);
    final state = ref.watch(gameControllerProvider);

    final data = deck.value;
    if (data != null && data.isPlayable && (best.hasValue || best.hasError)) {
      _prepare(data, best.value ?? 0);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: AppTheme.dark,
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _handleBack();
          },
          child: Scaffold(
            backgroundColor: GameColors.sky,
            body: SafeArea(
              child: _prepared
                  ? _game(state)
                  : deck.when(
                      skipLoadingOnRefresh: !deck.hasError,
                      loading: () => _waiting(const LoadingView()),
                      error: (error, _) => _waiting(
                        ErrorView(
                          message: errorMessage(error),
                          onRetry: _retry,
                        ),
                      ),
                      data: (deck) => _waiting(
                        deck.isPlayable
                            ? const LoadingView()
                            : const EmptyView(
                                message: AppStrings.gameUnplayable,
                              ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _retry() {
    // Kural seti yüklenemediyse o da yeniden okunur.
    if (ref.read(ruleSetProvider).hasError) ref.invalidate(ruleSetProvider);
    ref.invalidate(gameDeckProvider);
  }

  /// Oyun hazır değilken de geri dönülebilir.
  Widget _waiting(Widget child) => Stack(
    children: [
      Positioned.fill(child: child),
      Positioned(
        left: 14,
        top: 14,
        child: IconButton(
          tooltip: AppStrings.gameBack,
          icon: const Icon(Icons.arrow_back_rounded, color: GameColors.text),
          onPressed: _exit,
        ),
      ),
    ],
  );

  Widget _game(GameState state) {
    final controller = ref.read(gameControllerProvider.notifier);
    final mistake = state.currentMistake;
    final isCovered =
        state.phase == GamePhase.ready || state.phase == GamePhase.over;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final (mood, speech) = _kulState(state);

        return Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  isComplex: true,
                  painter: NightScenePainter(),
                ),
              ),
            ),
            const Positioned.fill(child: GameStars()),
            Positioned.fill(
              child: Column(
                children: [
                  if (!isCovered) ...[
                    GameHud(
                      lives: state.lives,
                      night: state.night,
                      score: state.score,
                      onBack: _handleBack,
                    ),
                    const SizedBox(height: GameConstants.hudGap),
                  ],
                  Expanded(child: _field(state)),
                ],
              ),
            ),
            if (!isCovered) ...[
              Positioned(
                right: 10,
                bottom: 10,
                child: GameMagnifierButton(
                  count: state.magnifiers,
                  timeLeft: state.magnifierLeft,
                  onPressed: controller.useMagnifier,
                ),
              ),
              _nightBanner(state, height),
            ],
            if (isCovered) _cover(state),
            Positioned(
              left: 0,
              right: 0,
              bottom: GameKul.bottom,
              child: GameKul(mood: mood, speech: speech, waving: !isCovered),
            ),
            if (state.phase == GamePhase.explaining && mistake != null)
              Positioned(
                top: 120,
                left: 14,
                right: 14,
                bottom: 0,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    child: GameExplanationCard(
                      mistake: mistake,
                      isLast: state.lives <= 0,
                      onContinue: controller.resumeAfterExplanation,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Üst çubuğun altındaki alan; adresler bunun dışına çizilmez.
  Widget _field(GameState state) => LayoutBuilder(
    builder: (context, constraints) {
      ref
          .read(gameControllerProvider.notifier)
          .setFieldHeight(constraints.maxHeight);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRect(
              child: Stack(
                children: [
                  for (final item in state.items)
                    _fallingItem(context, state, item, constraints.maxWidth),
                ],
              ),
            ),
          ),
          for (final effect in _effects) _catchEffect(effect),
        ],
      );
    },
  );

  Widget _fallingItem(
    BuildContext context,
    GameState state,
    FallingDomain item,
    double fieldWidth,
  ) {
    final trick = state.isMagnifierOn && item.isFake ? item.trick : null;
    final maxWidth = fieldWidth - 20;
    final measured = GameDomainChip.widthOf(context, item.domain, trick);
    final chipWidth = measured > maxWidth ? maxWidth : measured;
    final left = item.x * (maxWidth - chipWidth) + 10;

    return Positioned(
      key: ValueKey(item.key),
      left: left,
      top: item.y,
      width: chipWidth,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.enabled(context)
            ? GameConstants.spawnFade
            : Duration.zero,
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: GameDomainChip(
          domain: item.domain,
          trick: trick,
          onTap: () => _tap(item, Offset(left + chipWidth / 2, item.y)),
        ),
      ),
    );
  }

  /// Başlangıç ve sonuç katmanı. Altta Kül için yer bırakılır.
  Widget _cover(GameState state) => Positioned.fill(
    child: ColoredBox(
      color: GameColors.sky.withValues(alpha: 0.94),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              bottom: GameKul.bottom + GameKul.size,
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: state.phase == GamePhase.ready
                    ? GameStartLayer(
                        bestScore: state.bestScore,
                        onStart: _start,
                      )
                    : GameResultLayer(
                        state: state,
                        onReplay: _start,
                        onExit: _exit,
                      ),
              ),
            ),
          ),
          Positioned(
            left: 14,
            top: 14,
            child: IconButton(
              tooltip: AppStrings.gameBack,
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: GameColors.text,
              ),
              onPressed: _exit,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _nightBanner(GameState state, double height) => Positioned(
    left: 0,
    right: 0,
    top: height / 3,
    child: IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: state.elapsed < state.nightBannerUntil
            ? Text(
                AppStrings.gameNight(state.night),
                key: const Key('nightBanner'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: GameColors.text,
                ),
              )
            : const SizedBox.shrink(),
      ),
    ),
  );

  Widget _catchEffect(_Effect effect) => Positioned(
    key: ValueKey('effect-${effect.key}'),
    left: effect.position.dx - 30,
    width: 60,
    top: effect.position.dy,
    child: IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.enabled(context)
            ? const Duration(milliseconds: 900)
            : Duration.zero,
        onEnd: () {
          if (mounted) setState(() => _effects.remove(effect));
        },
        builder: (context, value, child) => Opacity(
          opacity: 1 - value,
          child: Transform.translate(
            offset: Offset(0, -46 * value),
            child: Transform.scale(scale: 1 + 0.2 * value, child: child),
          ),
        ),
        child: const Text(
          '+10',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: GameColors.good,
          ),
        ),
      ),
    ),
  );

  /// Kül'ün ifadesi ve sözü (Modül 11 `rule.md` Bölüm 5).
  (KulMood, String?) _kulState(GameState state) => switch (state.phase) {
    GamePhase.ready => (KulMood.sleepy, null),
    GamePhase.explaining => (KulMood.alarm, null),
    GamePhase.over => (
      state.score >= state.bestScore && state.score > 0
          ? KulMood.happy
          : KulMood.calm,
      null,
    ),
    GamePhase.playing || GamePhase.paused =>
      state.isMagnifierOn
          ? (KulMood.scan, AppStrings.gameMagnifierSpeech)
          : state.elapsed < state.nightBannerUntil
          ? (KulMood.happy, AppStrings.gameNewNightSpeech(state.night))
          : state.elapsed < state.happyUntil
          ? (KulMood.happy, AppStrings.gameCaught)
          : (
              KulMood.calm,
              state.elapsed < GameConstants.greetingDuration
                  ? AppStrings.gameGreeting
                  : null,
            ),
  };
}
