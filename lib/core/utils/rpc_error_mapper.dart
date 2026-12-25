import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_strings.dart';
import '../errors/app_exception.dart';
import 'database_error_mapper.dart';

/// Veritabanı fonksiyonlarının ve admin yazmalarının hata kodlarını
/// kullanıcıya gösterilebilir hatalara çevirir.
AppException mapRpcError(Object error) {
  if (error is PostgrestException) {
    switch (error.message) {
      case 'already_reported':
        return const AlreadyReportedException(AppStrings.alreadyReported);
      case 'already_appealed':
        return const AlreadyAppealedException(AppStrings.alreadyAppealed);
      case 'already_resolved':
        return const AppException(AppStrings.alreadyResolved);
      case 'rate_limited':
        return const AppException(AppStrings.rateLimited);
      case 'not_allowed':
        return const AppException(AppStrings.notAllowed);
      case 'not_found':
        return const AppException(AppStrings.notFound);
      case 'cannot_change_self':
        return const AppException(AppStrings.cannotChangeSelf);
      case 'family_role_locked':
        return const AppException(AppStrings.adminFamilyRoleLocked);
      case 'brand_required':
        return const AppException(AppStrings.brandRequired);
      case 'domain_taken':
        return const AppException(AppStrings.domainTaken);
      case 'invalid_code':
        return const AppException(AppStrings.invalidInviteCode);
      case 'invite_used':
        return const AppException(AppStrings.inviteUsed);
      case 'invite_expired':
        return const AppException(AppStrings.inviteExpired);
      case 'own_invite':
        return const AppException(AppStrings.ownInvite);
      case 'already_linked':
        return const AppException(AppStrings.alreadyLinked);
      case 'family_full':
        return const AppException(AppStrings.familyFull);
      case 'invite_limit':
        return const AppException(AppStrings.inviteLimit);
      case 'has_family_members':
        return const AppException(AppStrings.hasFamilyMembers);
      case 'not_linked':
        return const AppException(AppStrings.notLinked);
    }
    switch (error.code) {
      case '23505':
        return const AppException(AppStrings.duplicateRecord);
      case '23503':
        return const AppException(AppStrings.recordInUse);
      case '42501':
        return const AppException(AppStrings.notAllowed);
    }
  }
  return mapDatabaseError(error);
}
