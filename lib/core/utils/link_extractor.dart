/// Mesajda bulunan tek bir link.
class ExtractedLink {
  const ExtractedLink({
    required this.host,
    required this.isHttp,
    required this.isIp,
    required this.start,
    required this.end,
  });

  final String host;
  final bool isHttp;
  final bool isIp;

  /// Linkin metindeki başlangıç ve bitiş konumu.
  final int start;
  final int end;
}

/// Şemasız yazılmış alan adlarını tanımak için; puanlamada kullanılmaz.
const _knownTlds = {
  'com',
  'net',
  'org',
  'info',
  'biz',
  'tr',
  'io',
  'co',
  'me',
  'ly',
  'gl',
  'gd',
  'at',
  'id',
  'gy',
  'cc',
  'ws',
  'to',
  'link',
  'app',
  'xyz',
  'top',
  'click',
  'online',
  'site',
  'live',
  'icu',
  'shop',
  'cfd',
  'sbs',
  'lol',
  'buzz',
  'cyou',
  'rest',
  'monster',
  'support',
  'win',
  'bid',
  'loan',
  'work',
  'vip',
  'club',
};

final _linkPattern = RegExp(
  r'(?<![a-z0-9@._-])(?:(https?)://)?((?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,24}|\d{1,3}(?:\.\d{1,3}){3})(?::\d{1,5})?(?:[/?#][^\s]*)?',
  caseSensitive: false,
);

final _ipPattern = RegExp(r'^\d{1,3}(?:\.\d{1,3}){3}$');

/// Linkleri metindeki sırasıyla döndürür.
List<ExtractedLink> extractLinks(
  String text, {
  Set<String> extraTlds = const {},
}) {
  final links = <ExtractedLink>[];
  for (final match in _linkPattern.allMatches(text)) {
    final scheme = match.group(1)?.toLowerCase();
    final host = match.group(2)!.toLowerCase();
    final isIp = _ipPattern.hasMatch(host);

    if (scheme == null) {
      if (isIp) continue;
      final tld = host.split('.').last;
      if (!host.startsWith('www.') &&
          !_knownTlds.contains(tld) &&
          !extraTlds.contains(tld)) {
        continue;
      }
    }
    links.add(
      ExtractedLink(
        host: host,
        isHttp: scheme == 'http',
        isIp: isIp,
        start: match.start,
        end: match.end,
      ),
    );
  }
  return links;
}
