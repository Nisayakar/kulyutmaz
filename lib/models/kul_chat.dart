import '../widgets/kul_mascot.dart';
import 'kul_answer.dart';

class KulChatMessage {
  const KulChatMessage({
    required this.id,
    required this.fromUser,
    required this.text,
    this.mood,
    this.action,
    this.choices = const [],
    this.fromAi = false,
    this.maskedCount = 0,
    this.remaining,
  });

  /// Artan sayı.
  final int id;
  final bool fromUser;

  /// Yer tutucuları doldurulmuş metin.
  final String text;

  /// Yalnızca Kül'ün mesajında.
  final KulMood? mood;

  /// Yalnızca kullanıcının rolünde yolu varsa.
  final KulAction? action;

  /// "Bunu mu sormak istedin?" çipleri.
  final List<KulAnswer> choices;

  /// Cevap yapay zekâdan mı geldi.
  final bool fromAi;

  /// Soruda gizlenen kişisel bilgi sayısı.
  final int maskedCount;

  /// Yapay zekâ cevabından sonra bugün kalan soru hakkı.
  final int? remaining;
}

class KulChatState {
  const KulChatState({
    this.messages = const [],
    this.isTyping = false,
    this.isThinking = false,
    this.suggestions = const [],
    this.mood = KulMood.happy,
  });

  final List<KulChatMessage> messages;
  final bool isTyping;

  /// Yapay zekâ cevabı bekleniyor; bu sırada [isTyping] de `true`'dur.
  final bool isThinking;

  /// Giriş alanının üstündeki çipler.
  final List<KulAnswer> suggestions;

  /// Son Kül mesajının ifadesi.
  final KulMood mood;

  KulChatState copyWith({
    List<KulChatMessage>? messages,
    bool? isTyping,
    bool? isThinking,
    List<KulAnswer>? suggestions,
    KulMood? mood,
  }) => KulChatState(
    messages: messages ?? this.messages,
    isTyping: isTyping ?? this.isTyping,
    isThinking: isThinking ?? this.isThinking,
    suggestions: suggestions ?? this.suggestions,
    mood: mood ?? this.mood,
  );
}
