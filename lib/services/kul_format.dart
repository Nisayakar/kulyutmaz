import '../core/constants/app_strings.dart';
import '../models/kul_answer.dart';
import '../widgets/kul_mascot.dart';
import 'kul_matcher.dart';

String kulCategoryLabel(KulCategory category) => switch (category) {
  KulCategory.sohbet => AppStrings.kulCategoryChat,
  KulCategory.uygulama => AppStrings.kulCategoryApp,
  KulCategory.dolandiricilik => AppStrings.kulCategoryFraud,
};

String kulMoodLabel(KulMood mood) => switch (mood) {
  KulMood.calm => AppStrings.kulMoodCalm,
  KulMood.scan => AppStrings.kulMoodScan,
  KulMood.alert => AppStrings.kulMoodAlert,
  KulMood.alarm => AppStrings.kulMoodAlarm,
  KulMood.happy => AppStrings.kulMoodHappy,
  KulMood.sleepy => AppStrings.kulMoodSleepy,
};

/// "Soru dene" sonucunun metni.
String kulTryResultText(KulMatchResult result) {
  int percent(KulMatch match) => (match.score * 100).round();

  final best = result.best;
  if (best != null) {
    return AppStrings.kulTryMatch(best.answer.title, percent(best));
  }
  final closest = result.suggestions.firstOrNull;
  return closest == null
      ? AppStrings.kulTryNoMatch
      : AppStrings.kulTryUnsure(closest.answer.title, percent(closest));
}
