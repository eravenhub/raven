// ignore_for_file: unused_import

import 'package:dio/dio.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/repository/zip.dart';
import 'package:klaws/util/util.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/repository/dio_logging.dart';
import 'package:raven/features/subscriptions/repository/subscriptions_interactions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:crypto/crypto.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/pointers/pointers.dart';
import 'package:klaws/model/publisher/metadata.dart' hide Headers;
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/hive/boxes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:klaws/klaws.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/common/repository/favicon_provider.dart';
import 'package:raven/features/subscriptions/model/rss_publisher.dart';
import 'package:rss_dart/dart_rss.dart';
part 'providers.g.dart';

@riverpod
Future<Publisher> savePublisher(Ref ref, {required String url}) async {
  final publisherNotifier = ref.read(publisherNotifierProvider.notifier);
  if (Uri.parse(url).scheme == 'file') {
    final contents = await File.fromUri(Uri.parse(url)).readAsString();
    if (_isRssXml(contents)) {
      return _saveRSSPublisher(url, publisherNotifier);
    }
    return _saveRavenPublisher(url, publisherNotifier);
  }

  var head = await createLoggedDio().head(url);
  var contentType = head.headers.value(Headers.contentTypeHeader);
  if (contentType != null && contentType.contains("xml")) {
    return _saveRSSPublisher(url, publisherNotifier);
  } else {
    return _saveRavenPublisher(url, publisherNotifier);
  }
}

@riverpod
Future<Publisher> saveRavenPublisher(Ref ref, {required String url}) {
  final publisherNotifier = ref.read(publisherNotifierProvider.notifier);
  return _saveRavenPublisher(url, publisherNotifier);
}

Future<Publisher> _saveRavenPublisher(
  String url,
  PublisherNotifier publisherNotifier,
) async {
  final uri = Uri.parse(url);
  final cleanUrl = uri.scheme == 'file'
      ? url
      : uri.replace(query: '', fragment: '').toString();
  final contents = await _readSource(cleanUrl);
  String id = md5.convert(utf8.encode(cleanUrl)).toString();
  final publishers = Hive.box<Publisher>(MyBox.publishers);

  var publisherMetadata = PublisherMetadata.fromJson(json.decode(contents));
  Publisher publisher = Publisher(
    id: id,
    hasCustomSupport: publisherMetadata.supportsCustomCategory,
    metadata: publisherMetadata,
    hasSearchSupport: publisherMetadata.searchUrl.isNotEmpty,
    homePage: publisherMetadata.homePage,
    iconUrl: publisherMetadata.iconUrl,
    name: publisherMetadata.name,
    siteCategories: publisherMetadata.category,
  );
  if (publishers.containsKey(publisher.id)) {
    publishers.delete(publisher.id);
  }
  publishers.put(publisher.id, publisher);
  await Hive.box<String>(MyBox.publisherSources).put(publisher.id, cleanUrl);
  publisherNotifier.refresh();
  return publisher;
}

@riverpod
Future<Publisher> saveRSSPublisher(Ref ref, {required String url}) {
  final publisherNotifier = ref.read(publisherNotifierProvider.notifier);
  return _saveRSSPublisher(url, publisherNotifier);
}

Future<Publisher> _saveRSSPublisher(
  String url,
  PublisherNotifier publisherNotifier,
) async {
  final uri = Uri.parse(url);
  final webFeed = uri.scheme == 'file'
      ? WebFeed.fromXmlString(await File.fromUri(uri).readAsString())
      : await WebFeed.fromUrl(url);
  final homepage =
      webFeed.links.firstOrNull ?? (uri.scheme == 'file' ? '' : url);
  var publisher = RssPublisher(
    id: uri.scheme == 'file'
        ? "RSS#${md5.convert(utf8.encode(url))}"
        : "RSS#${url.replaceAll("[^0-9A-Za-z]", "")}",
    name: webFeed.title,
    homePage: url,
    hasSearchSupport: false,
    hasCustomSupport: false,
    iconUrl: faviconUrl(homepage),
    siteCategories: [],
  );
  addUserSubscription(publisher, MapEntry("", ""));
  Hive.box<Publisher>(MyBox.publishers).put(publisher.id, publisher);
  await Hive.box<String>(MyBox.publisherSources).put(publisher.id, url);
  publisherNotifier.refresh();
  return publisher;
}

@riverpod
Future<Watch> downloadWatch(Ref ref, {required String url}) async {
  final watchNotifier = ref.read(watchesNotifierProvider.notifier);
  final uri = Uri.parse(url);
  final cleanUrl = uri.scheme == 'file'
      ? url
      : uri.replace(query: '', fragment: '').toString();
  final contents = await _readSource(cleanUrl);
  String id = md5.convert(utf8.encode(cleanUrl)).toString();
  final watches = Hive.box<Watch>(MyBox.watches);

  var watch = Watch.fromJson(json.decode(contents));
  if (watches.containsKey(id)) {
    watches.delete(id);
  }
  watches.put(id, watch);
  await Hive.box<String>(MyBox.watchSources).put(id, cleanUrl);
  watchNotifier.refresh();
  return watch;
}

@riverpod
Future<Trends> downloadTrend(Ref ref, {required String url}) async {
  final trendsNotifier = ref.read(trendsNotifierProvider.notifier);
  final uri = Uri.parse(url);
  final cleanUrl = uri.scheme == 'file'
      ? url
      : uri.replace(query: '', fragment: '').toString();
  final contents = await _readSource(cleanUrl);

  var trend = Trends.fromJson(json.decode(contents));
  await trendsNotifier.addTrend(trend, sourceUrl: cleanUrl);
  return trend;
}

Future<String> _readSource(String url) async {
  final uri = Uri.parse(url);
  if (uri.scheme == 'file') {
    return File.fromUri(uri).readAsString();
  }

  final response = await createLoggedDio().get<String>(
    url,
    options: Options(responseType: ResponseType.plain),
  );
  final data = response.data;
  if (data == null) {
    throw FormatException('Source returned no content: $url');
  }
  return data;
}

bool _isRssXml(String contents) {
  final normalized = contents.trimLeft().toLowerCase();
  return normalized.startsWith('<?xml') ||
      normalized.startsWith('<rss') ||
      normalized.startsWith('<feed') ||
      normalized.startsWith('<rdf:rdf');
}
