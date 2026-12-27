import '../widgets/kul_mascot.dart';
import 'app_role.dart';

enum KulCategory {
  sohbet,
  uygulama,
  dolandiricilik;

  String get code => name;

  static KulCategory? fromCode(String? code) {
    for (final category in KulCategory.values) {
      if (category.code == code) return category;
    }
    return null;
  }
}

enum KulAction {
  analyze('analyze'),
  history('history'),
  reports('reports'),
  feed('feed'),
  family('family'),
  joinFamily('join_family'),
  familyAlerts('family_alerts'),
  settings('settings'),
  profile('profile'),
  howItWorks('how_it_works');

  const KulAction(this.code);

  final String code;

  static KulAction? fromCode(String? code) {
    for (final action in KulAction.values) {
      if (action.code == code) return action;
    }
    return null;
  }
}

/// Kül'ün hazır cevabı (`kul_answers` satırı).
class KulAnswer {
  const KulAnswer({
    required this.id,
    required this.title,
    required this.category,
    required this.mood,
    required this.action,
    required this.roles,
    required this.sortOrder,
    required this.examples,
    required this.keywords,
    required this.answer,
    required this.isActive,
  });

  /// Bilinmeyen `category` veya `mood` kodunda [FormatException] fırlatır.
  factory KulAnswer.fromJson(Map<String, dynamic> json) {
    final category = KulCategory.fromCode(json['category'] as String?);
    final mood = KulMood.values.asNameMap()[json['mood']];
    if (category == null || mood == null) {
      throw const FormatException('Bilinmeyen Kül cevabı kodu');
    }
    return KulAnswer(
      id: json['id'] as int,
      title: json['title'] as String,
      category: category,
      mood: mood,
      action: KulAction.fromCode(json['action'] as String?),
      roles: [
        for (final code in json['roles'] as List<dynamic>)
          ?AppRole.fromCode(code as String),
      ],
      sortOrder: json['sort_order'] as int,
      examples: List<String>.from(json['examples'] as List<dynamic>),
      keywords: List<String>.from(json['keywords'] as List<dynamic>),
      answer: json['answer'] as String,
      isActive: json['is_active'] as bool,
    );
  }

  /// Bilinmeyen kodlu satırlar atlanır.
  static List<KulAnswer> listFromJson(List<dynamic> rows) {
    final answers = <KulAnswer>[];
    for (final row in rows) {
      try {
        answers.add(KulAnswer.fromJson(row as Map<String, dynamic>));
      } on FormatException {
        continue;
      }
    }
    return answers;
  }

  final int id;
  final String title;
  final KulCategory category;
  final KulMood mood;
  final KulAction? action;
  final List<AppRole> roles;
  final int sortOrder;
  final List<String> examples;
  final List<String> keywords;
  final String answer;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category.code,
    'mood': mood.name,
    'action': action?.code,
    'roles': [for (final role in roles) role.code],
    'sort_order': sortOrder,
    'examples': examples,
    'keywords': keywords,
    'answer': answer,
    'is_active': isActive,
  };
}
