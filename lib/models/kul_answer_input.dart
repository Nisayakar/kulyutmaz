import '../widgets/kul_mascot.dart';
import 'app_role.dart';
import 'kul_answer.dart';

/// Admin'in kaydettiği cevap alanları.
class KulAnswerInput {
  const KulAnswerInput({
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
    'title': title.trim(),
    'category': category.code,
    'mood': mood.name,
    'action': action?.code,
    'roles': [for (final role in roles) role.code],
    'sort_order': sortOrder,
    'examples': examples,
    'keywords': keywords,
    'answer': answer.trim(),
    'is_active': isActive,
  };
}
