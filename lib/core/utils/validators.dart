import '../constants/analysis_constants.dart';
import '../constants/app_strings.dart';

class Validators {
  Validators._();

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _letterPattern = RegExp(r'\p{L}', unicode: true);
  static final _digitPattern = RegExp(r'[0-9]');
  static final _codePattern = RegExp(r'^[0-9]{6}$');
  static final _inviteCodePattern = RegExp(r'^[A-Z0-9]{8}$');
  static final _domainPattern = RegExp(
    r'^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,24}$',
  );

  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Ad soyad gerekli.';
    if (text.length < 2 || text.length > 80) {
      return 'Ad soyad 2 ile 80 karakter arasında olmalı.';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'E-posta gerekli.';
    if (!_emailPattern.hasMatch(text)) return 'Geçerli bir e-posta adresi gir.';
    return null;
  }

  static String? password(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Şifre gerekli.';
    if (text.length < 8) return 'Şifre en az 8 karakter olmalı.';
    if (!_letterPattern.hasMatch(text) || !_digitPattern.hasMatch(text)) {
      return 'Şifre en az bir harf ve bir rakam içermeli.';
    }
    return null;
  }

  /// Giriş ekranı için: yalnızca boş olup olmadığını denetler.
  static String? loginPassword(String? value) {
    if ((value?.trim() ?? '').isEmpty) return 'Şifre gerekli.';
    return null;
  }

  static String? passwordConfirm(String? value, String password) {
    if ((value?.trim() ?? '') != password.trim()) {
      return 'Şifreler eşleşmiyor.';
    }
    return null;
  }

  static String? requiredSelection(Object? value) {
    if (value == null) return 'Lütfen bir seçim yap.';
    return null;
  }

  static String? messageText(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.emptyMessage;
    if (text.length > maxMessageLength) return AppStrings.messageTooLong;
    return null;
  }

  static String? resetCode(String? value) {
    if (!_codePattern.hasMatch(value?.trim() ?? '')) {
      return 'Kod 6 haneli olmalı.';
    }
    return null;
  }

  static String? appealReason(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.appealReasonEmpty;
    if (text.length < 5) return AppStrings.appealReasonTooShort;
    if (text.length > 500) return AppStrings.appealReasonTooLong;
    return null;
  }

  static String? domain(String? value) {
    final text = value?.trim().toLowerCase() ?? '';
    if (text.isEmpty) return AppStrings.domainEmpty;
    if (text.length > 253 || !_domainPattern.hasMatch(text)) {
      return AppStrings.domainInvalid;
    }
    return null;
  }

  /// Değer `extractInviteCode` ile koda çevrilmiş gelir.
  static String? inviteCode(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.inviteCodeEmpty;
    if (!_inviteCodePattern.hasMatch(text)) return AppStrings.inviteCodeInvalid;
    return null;
  }

  static String? familyNote(String? value) =>
      _length(value, 0, 300, AppStrings.familyNoteTooLong);

  static String? brandName(String? value) =>
      _length(value, 2, 60, AppStrings.adminBrandNameInvalid);

  static String? categoryName(String? value) =>
      _length(value, 2, 40, AppStrings.adminCategoryNameInvalid);

  static String? categoryDescription(String? value) =>
      _length(value, 0, 200, AppStrings.adminCategoryDescriptionInvalid);

  static String? ruleName(String? value) =>
      _length(value, 2, 60, AppStrings.adminRuleNameInvalid);

  static String? ruleDescription(String? value) =>
      _length(value, 10, 300, AppStrings.adminRuleDescriptionInvalid);

  static String? ruleWeight(String? value) {
    final weight = int.tryParse(value?.trim() ?? '');
    if (weight == null || weight < -100 || weight > 100) {
      return AppStrings.adminRuleWeightInvalid;
    }
    return null;
  }

  static String? kulTitle(String? value) =>
      _length(value, 3, 60, AppStrings.kulTitleInvalid);

  static String? kulAnswer(String? value) =>
      _length(value, 10, 600, AppStrings.kulAnswerInvalid);

  static String? kulSortOrder(String? value) {
    final order = int.tryParse(value?.trim() ?? '');
    if (order == null || order < 0 || order > 999) {
      return AppStrings.kulSortOrderInvalid;
    }
    return null;
  }

  static final _gameDomainPattern = RegExp(r'^[a-z0-9][a-z0-9.-]*[a-z0-9]$');

  static String normalizeGameDomain(String value) => value.trim().toLowerCase();

  static String? gameDomain(
    String? value, {
    required Set<String> officialDomains,
  }) {
    final text = normalizeGameDomain(value ?? '');
    if (text.length < 4 ||
        text.length > 80 ||
        !_gameDomainPattern.hasMatch(text)) {
      return AppStrings.gameDomainInvalid;
    }
    if (officialDomains.contains(text)) return AppStrings.gameDomainOfficial;
    return null;
  }

  static String? gameTrick(String? value, String domain) {
    final text = value?.trim() ?? '';
    if (text.isEmpty ||
        text.length > 40 ||
        !normalizeGameDomain(domain).contains(text)) {
      return AppStrings.gameTrickInvalid;
    }
    return null;
  }

  static String? gameReason(String? value) =>
      _length(value, 10, 160, AppStrings.gameReasonInvalid);

  static String? _length(String? value, int min, int max, String error) {
    final length = value?.trim().length ?? 0;
    return length < min || length > max ? error : null;
  }
}
