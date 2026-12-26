import 'package:hive_ce_flutter/adapters.dart';
import 'package:raven/features/settings/model/options.dart';
import 'package:raven/features/settings/model/settings.dart';

String faviconUrl(String siteUrl, {FaviconProvider? provider, int? size}) {
  final url = siteUrl.trim();
  if (url.isEmpty) return '';

  if (size != null && !const {16, 32, 64, 128, 180, 192}.contains(size)) {
    throw ArgumentError.value(size, 'size', 'Unsupported favicon size.');
  }

  final selectedProvider =
      provider ??
      (Hive.isBoxOpen('settings')
          ? _providerFromSetting(Settings().get(Settings.faviconsProvider))
          : FaviconProvider.faviconis);

  return switch (selectedProvider) {
    FaviconProvider.faviconis => 'https://favicon.is/$url',
    FaviconProvider.google => Uri.https('www.google.com', '/s2/favicons', {
      'domain_url': url,
      'sz': '64',
    }).toString(),
    FaviconProvider.duckduckgo => _duckDuckGoFaviconUrl(url),
    FaviconProvider.twentyIcons => _twentyIconsFaviconUrl(url, size: size),
  };
}

FaviconProvider _providerFromSetting(Object? value) {
  return switch (value) {
    'google' => FaviconProvider.google,
    'duckduckgo' => FaviconProvider.duckduckgo,
    'twentyIcons' => FaviconProvider.twentyIcons,
    _ => FaviconProvider.faviconis,
  };
}

String _duckDuckGoFaviconUrl(String url) {
  final host = _siteHost(url);
  if (host.isEmpty) return '';
  return 'https://icons.duckduckgo.com/ip3/$host.ico';
}

String _twentyIconsFaviconUrl(String url, {int? size}) {
  final host = _siteHost(url);
  if (host.isEmpty) return '';
  return Uri.https(
    'twenty-icons.com',
    '/$host${size == null ? '' : '/$size'}',
  ).toString();
}

String _siteHost(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && uri.hasAuthority
      ? uri.host
      : Uri.tryParse('https://$url')?.host ?? '';
}
