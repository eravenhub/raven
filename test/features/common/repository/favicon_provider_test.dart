import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/common/repository/favicon_provider.dart';
import 'package:raven/features/settings/model/options.dart';
import 'package:raven/features/settings/model/settings.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-favicon-provider-test',
    );
    Hive.init(tempDirectory.path);
    await Hive.openBox('settings');
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  group('faviconUrl', () {
    test('uses the provider selected in settings', () {
      Settings().put(Settings.faviconsProvider, FaviconProvider.google.name);

      final uri = Uri.parse(faviconUrl('https://example.org'));

      expect(uri.host, 'www.google.com');
      expect(uri.queryParameters['domain_url'], 'https://example.org');
    });

    test('uses the Favicon.is provider', () {
      expect(
        faviconUrl(
          'https://example.org/article',
          provider: FaviconProvider.faviconis,
        ),
        'https://favicon.is/https://example.org/article',
      );
    });

    test('uses Google with the requested site URL', () {
      final uri = Uri.parse(
        faviconUrl(
          'https://example.org/article',
          provider: FaviconProvider.google,
        ),
      );

      expect(uri.origin, 'https://www.google.com');
      expect(uri.path, '/s2/favicons');
      expect(uri.queryParameters, {
        'domain_url': 'https://example.org/article',
        'sz': '64',
      });
    });

    test('uses the site host for DuckDuckGo', () {
      expect(
        faviconUrl(
          'https://news.example.org/article',
          provider: FaviconProvider.duckduckgo,
        ),
        'https://icons.duckduckgo.com/ip3/news.example.org.ico',
      );
      expect(
        faviconUrl('news.example.org', provider: FaviconProvider.duckduckgo),
        'https://icons.duckduckgo.com/ip3/news.example.org.ico',
      );
    });

    test('uses the site host and optional size for Twenty Icons', () {
      expect(
        faviconUrl(
          'https://news.example.org/article',
          provider: FaviconProvider.twentyIcons,
        ),
        'https://twenty-icons.com/news.example.org',
      );
      expect(
        faviconUrl(
          'https://news.example.org/article',
          provider: FaviconProvider.twentyIcons,
          size: 128,
        ),
        'https://twenty-icons.com/news.example.org/128',
      );
    });

    test('rejects unsupported Twenty Icons sizes', () {
      expect(
        () => faviconUrl(
          'https://example.org',
          provider: FaviconProvider.twentyIcons,
          size: 24,
        ),
        throwsArgumentError,
      );
    });

    test('returns an empty URL for an empty site URL', () {
      expect(faviconUrl('', provider: FaviconProvider.google), isEmpty);
    });
  });
}
