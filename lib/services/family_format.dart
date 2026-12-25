import '../core/constants/app_strings.dart';
import '../core/utils/date_formatter.dart';
import '../models/family_invite.dart';
import '../models/family_person.dart';
import '../models/send_alert_result.dart';

final _nonAlphanumeric = RegExp(r'[^\p{L}\p{N}]', unicode: true);
final _standaloneCode = RegExp(
  r'(?<![\p{L}\p{N}])[A-Z0-9]{8}(?![\p{L}\p{N}])',
  unicode: true,
);

/// Harf ve rakam dışındaki karakterleri siler, harfleri büyütür: ' abcd-2345 ' → 'ABCD2345'.
/// toUpperCase dil kuralı kullanmaz ('i' → 'I').
String normalizeInviteCode(String raw) =>
    raw.replaceAll(_nonAlphanumeric, '').toUpperCase();

/// Girilen veya yapıştırılan metinden kodu çıkarır: metinde tek başına duran
/// 8 karakterlik [A-Z0-9] dizisi varsa ilki, yoksa [normalizeInviteCode] sonucu.
String extractInviteCode(String raw) =>
    _standaloneCode.firstMatch(raw)?.group(0) ?? normalizeInviteCode(raw);

/// Notu sadeleştirir: baş/son boşluk silinir, boşsa null.
String? normalizeFamilyNote(String raw) {
  final note = raw.trim();
  return note.isEmpty ? null : note;
}

/// Paylaşılan davet metni.
String inviteShareText(FamilyInvite invite) =>
    AppStrings.familyInviteShare(invite.code, formatDateTime(invite.expiresAt));

/// Davet kodunun alt yazısı: süresi dolduysa 'Süresi doldu', değilse 'Son geçerlilik: {formatDateTime(expiresAt)}'.
String inviteExpiryText(FamilyInvite invite, DateTime now) =>
    invite.isExpiredAt(now)
    ? AppStrings.familyInviteExpired
    : '${AppStrings.familyInviteValidUntil}: '
          '${formatDateTime(invite.expiresAt)}';

/// Uyarı gönderiminin sonuç mesajı (rule.md Bölüm 4).
String sendAlertResultMessage(SendAlertResult result) {
  if (result.sent == 0) return AppStrings.familyAlertAlreadySent;
  final sent = AppStrings.familyAlertSent(result.sent);
  return result.skipped == 0
      ? sent
      : '$sent ${AppStrings.familyAlertSkipped(result.skipped)}';
}

/// Ana sayfa kartlarının alt yazıları.
String familyHomeSubtitle(int memberCount) => memberCount == 0
    ? AppStrings.familyHomeEmptySubtitle
    : '$memberCount ${AppStrings.familyMemberCountSuffix}';

String familyAlertsSubtitle(int unreadCount) => unreadCount == 0
    ? AppStrings.familyNoNewAlert
    : '$unreadCount ${AppStrings.familyUnreadAlertSuffix}';

String familyLinksSubtitle(List<FamilyPerson> people) => people.isEmpty
    ? AppStrings.familyNoLinkSubtitle
    : people.map((person) => person.fullName).join(', ');
