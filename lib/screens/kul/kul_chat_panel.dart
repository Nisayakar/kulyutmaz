import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/motion.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/name_utils.dart';
import '../../models/app_role.dart';
import '../../models/kul_answer.dart';
import '../../models/kul_chat.dart';
import '../../models/risk_level.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kul_chat_controller.dart';
import '../../providers/kul_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/pulse_dot.dart';
import 'kul_input_bar.dart';
import 'kul_message_bubble.dart';
import 'kul_typing_bubble.dart';

/// Kül ile sohbet; `KulSheetPage` içinde alttan açılan panel olarak gösterilir.
class KulChatPanel extends ConsumerStatefulWidget {
  const KulChatPanel({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  ConsumerState<KulChatPanel> createState() => _KulChatPanelState();
}

class _KulChatPanelState extends ConsumerState<KulChatPanel> {
  static const _radius = BorderRadius.vertical(top: Radius.circular(32));
  static const _mascotSize = 96.0;

  /// Kül'ün panelin dışında kalan kısmı.
  static const _mascotOverflow = 48.0;

  final _input = TextEditingController();
  final _scroll = ScrollController();

  double _keyboardHeight = 0;

  bool get _isFamily => widget.basePath == '/family';

  KulChatController get _chat => ref.read(kulChatProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Yeni eklenen cevaplar hemen kullanılsın, başarısız indirme yeniden
    // denensin; eldeki liste bu sırada gösterilmeye devam eder.
    scheduleMicrotask(() {
      if (mounted) ref.invalidate(kulAnswersProvider);
    });
    ref.listenManual(kulAnswersProvider, (_, next) {
      final answers = next.value;
      if (answers == null || next.isLoading) return;
      scheduleMicrotask(() {
        if (mounted) _chat.updateAnswers(answers);
      });
    });
    ref.listenManual(kulAiEnabledProvider, (_, next) {
      final enabled = next.value;
      if (enabled == null) return;
      scheduleMicrotask(() {
        if (mounted) _chat.setAiEnabled(enabled);
      });
    }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chat.typingDelay = Motion.enabled(context)
        ? const Duration(milliseconds: 600)
        : Duration.zero;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboardHeight > _keyboardHeight) _scrollToLatest();
    _keyboardHeight = keyboardHeight;
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  AppRole get _role =>
      ref.read(roleStateProvider).value?.role ??
      (_isFamily ? AppRole.familyViewer : AppRole.user);

  /// Cevaplar ve profil hazır olunca karşılama eklenir; `start` bir kez çalışır.
  void _startWhenReady(List<KulAnswer> answers) {
    if (ref.read(kulChatProvider).messages.isNotEmpty) return;
    final profile = ref.watch(currentProfileProvider);
    if (profile.isLoading && !profile.hasValue) return;
    final fullName = profile.value?.fullName;
    final firstName = fullName == null ? null : firstNameOf(fullName);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _chat.start(answers: answers, firstName: firstName, role: _role);
    });
  }

  /// Yeni içerik çizildikten sonra listeyi en alta kaydırır.
  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_scroll.hasClients) return;
      if (Motion.enabled(context)) {
        await _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
      // Tembel listede son konum kaydırdıkça kesinleşir.
      if (mounted && _scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty || ref.read(kulChatProvider).isTyping) {
      return;
    }
    _input.clear();
    unawaited(_chat.ask(text));
  }

  void _choose(KulAnswer answer) {
    unawaited(_chat.choose(answer));
  }

  void _openVoiceMode() {
    FocusScope.of(context).unfocus();
    unawaited(context.push('${widget.basePath}/kul/sesli'));
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(kulChatProvider);
    final answers = ref.watch(kulAnswersProvider);
    ref.listen(
      kulChatProvider.select(
        (state) => (state.messages.lastOrNull?.id, state.isTyping),
      ),
      (_, _) => _scrollToLatest(),
    );

    final screenHeight = MediaQuery.sizeOf(context).height;
    final panel = LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        // Kısa ekranda Kül ekranın dışına taşmasın.
        height: math.min(
          screenHeight * 0.92,
          constraints.maxHeight - _mascotOverflow,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: _surface(context, chat, answers)),
            Positioned(
              top: -_mascotOverflow,
              left: 0,
              right: 0,
              child: Center(child: _mascot(chat)),
            ),
          ],
        ),
      ),
    );

    // Yakınlar çoğunlukla yaşça büyüktür; yazılar en az %15 büyük çizilir.
    return _isFamily
        ? MediaQuery.withClampedTextScaling(minScaleFactor: 1.15, child: panel)
        : panel;
  }

  Widget _mascot(KulChatState chat) {
    return KulMascot(
      mood: chat.isTyping ? KulMood.scan : chat.mood,
      size: _mascotSize,
    );
  }

  Widget _surface(
    BuildContext context,
    KulChatState chat,
    AsyncValue<List<KulAnswer>> answers,
  ) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return DecoratedBox(
      // Kenar çizgisi içeriğin üstünde kalsın.
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: _radius,
        border: isLight
            ? null
            : Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radius,
          boxShadow: isLight
              ? const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: theme.colorScheme.surface,
          borderRadius: _radius,
          clipBehavior: Clip.antiAlias,
          // Klavye açılınca içerik yukarı kalkar.
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Stack(
              children: [
                Column(
                  children: [
                    const SizedBox(height: 52),
                    _title(chat),
                    Expanded(child: _body(chat, answers)),
                  ],
                ),
                Positioned(top: 14, left: 16, right: 16, child: _topBar()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(KulChatState chat, AsyncValue<List<KulAnswer>> answers) {
    return answers.when(
      // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
      skipLoadingOnRefresh: !answers.hasError,
      // Arka plandaki yenileme başarısız olursa eldeki liste kalır.
      skipError: answers.hasValue,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(kulAnswersProvider),
      ),
      data: (data) {
        _startWhenReady(data);
        return _conversation(chat);
      },
    );
  }

  Widget _topBar() {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        icon: const Icon(Icons.keyboard_arrow_down),
        tooltip: AppStrings.kulPanelClose,
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  /// Kül'ün altındaki adı ve durum satırı.
  Widget _title(KulChatState chat) {
    return Column(
      children: [
        const Text(
          AppStrings.kulName,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Builder(
          builder: (context) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _status(context, chat),
          ),
        ),
      ],
    );
  }

  Widget _status(BuildContext context, KulChatState chat) {
    final theme = Theme.of(context);
    final text = chat.isThinking
        ? AppStrings.kulStatusThinking
        : chat.isTyping
        ? AppStrings.kulStatusTyping
        : AppStrings.kulStatusOnline;

    return Row(
      key: ValueKey(text),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (text == AppStrings.kulStatusOnline) ...[
          PulseDot(color: riskLevelColor(context, RiskLevel.low), size: 8),
          const SizedBox(width: 6),
        ],
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _conversation(KulChatState chat) {
    final busy = chat.isTyping;

    return Column(
      children: [
        Expanded(child: _messages(chat, busy)),
        if (chat.suggestions.isNotEmpty) _suggestions(chat.suggestions, busy),
        SafeArea(
          top: false,
          child: KulInputBar(
            controller: _input,
            isTyping: chat.isTyping,
            onVoice: _openVoiceMode,
            onSend: _send,
          ),
        ),
      ],
    );
  }

  /// İlk öğe gizlilik notudur; mesajlar altına sırayla dizilir.
  Widget _messages(KulChatState chat, bool busy) {
    final messages = chat.messages;
    final typing = chat.isTyping ? 1 : 0;

    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: 1 + messages.length + typing,
      // Eski mesajlar silinince kalanların giriş animasyonu tekrarlanmaz.
      findChildIndexCallback: (key) {
        final id = (key as ValueKey<int>).value;
        final index = messages.indexWhere((message) => message.id == id);
        return index < 0 ? null : index + 1;
      },
      itemBuilder: (context, index) {
        if (index == 0) return _privacyNote();
        final position = index - 1;
        if (position == messages.length) {
          return const Padding(
            key: ValueKey(-1),
            padding: EdgeInsets.only(top: 12),
            child: KulTypingBubble(),
          );
        }

        final message = messages[position];
        return Padding(
          key: ValueKey(message.id),
          padding: EdgeInsets.only(top: position == 0 ? 0 : 12),
          child: FadeSlideIn(
            child: message.fromUser
                ? _userBubble(message.text)
                : KulMessageBubble(
                    message: message,
                    role: _role,
                    onAction: (path) => context.push(path),
                    onChoice: busy ? null : _choose,
                    // Art arda gelenlerde yalnızca sonuncusunda Kül görünür.
                    showMascot:
                        position == messages.length - 1 ||
                        messages[position + 1].fromUser,
                  ),
          ),
        );
      },
    );
  }

  Widget _privacyNote() {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final aiEnabled = ref.watch(kulAiEnabledProvider).value ?? true;

    return Padding(
      key: const ValueKey(-2),
      padding: const EdgeInsets.only(bottom: 12),
      child: Builder(
        builder: (context) => Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(Icons.lock_outline, size: 14, color: color),
                ),
              ),
              TextSpan(
                text: aiEnabled
                    ? AppStrings.kulPrivacyNote
                    : AppStrings.kulPrivacyNoteOffline,
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _userBubble(String text) {
    return Builder(
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        return Align(
          alignment: Alignment.centerRight,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(4),
                bottomLeft: Radius.circular(18),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _suggestions(List<KulAnswer> suggestions, bool busy) {
    return SizedBox(
      height: 44,
      child: Builder(
        builder: (context) {
          final colorScheme = Theme.of(context).colorScheme;
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: suggestions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final answer = suggestions[index];
              return Center(
                child: ActionChip(
                  label: Text(answer.title),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                  color: WidgetStatePropertyAll(
                    colorScheme.surfaceContainerHigh,
                  ),
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  onPressed: busy ? null : () => _choose(answer),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
