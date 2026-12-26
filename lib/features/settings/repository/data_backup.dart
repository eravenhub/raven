import 'dart:convert';
import 'dart:io';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/subscriptions/repository/local_source_file.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';
import 'package:path/path.dart' as p;

class DataBackup {
  DataBackup._();

  static const _format = 'raven-backup';
  static const _version = 1;

  static const _boxNames = [
    MyBox.publishers,
    MyBox.publisherSources,
    MyBox.savedArticles,
    MyBox.bookmarkedArticles,
    MyBox.userSubscriptions,
    MyBox.groups,
    MyBox.watches,
    MyBox.watchSources,
    MyBox.userWatches,
    MyBox.trends,
    MyBox.trendSources,
    MyBox.settings,
    MyBox.searchHistory,
    MyBox.bannedWords,
    MyBox.blockedWords,
  ];

  static Future<String> create() async {
    final settings = Hive.box<dynamic>(MyBox.settings);
    final localFiles = await _exportLocalFiles();
    return jsonEncode({
      'format': _format,
      'version': _version,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'localFiles': localFiles,
      'boxes': {
        MyBox.publishers: _entries(
          Hive.box<Publisher>(MyBox.publishers),
          (value) => value.toJson(),
        ),
        MyBox.publisherSources: _entries(
          Hive.box<String>(MyBox.publisherSources),
          (value) => value,
        ),
        MyBox.savedArticles: _entries(
          Hive.box<HiveArticle>(MyBox.savedArticles),
          _encodeArticle,
        ),
        MyBox.bookmarkedArticles: _entries(
          Hive.box<HiveArticle>(MyBox.bookmarkedArticles),
          _encodeArticle,
        ),
        MyBox.userSubscriptions: _entries(
          Hive.box<UserSubscription>(MyBox.userSubscriptions),
          _encodeSubscription,
        ),
        MyBox.groups: _entries(Hive.box<Group>(MyBox.groups), _encodeGroup),
        MyBox.watches: _entries(
          Hive.box<Watch>(MyBox.watches),
          (value) => value.toJson(),
        ),
        MyBox.watchSources: _entries(
          Hive.box<String>(MyBox.watchSources),
          (value) => value,
        ),
        MyBox.userWatches: _entries(
          Hive.box<UserWatch>(MyBox.userWatches),
          _encodeUserWatch,
        ),
        MyBox.trends: _entries(
          Hive.box<Trends>(MyBox.trends),
          (value) => value.toJson(),
        ),
        MyBox.trendSources: _entries(
          Hive.box<dynamic>(MyBox.trendSources),
          _encodeDynamic,
        ),
        MyBox.settings: _entries(
          settings,
          _encodeDynamic,
          include: (key) => key != 'temp-dir',
        ),
        MyBox.searchHistory: _entries(
          Hive.box<String>(MyBox.searchHistory),
          (value) => value,
        ),
        MyBox.bannedWords: _entries(
          Hive.box<String>(MyBox.bannedWords),
          (value) => value,
        ),
        MyBox.blockedWords: _entries(
          Hive.box<String>(MyBox.blockedWords),
          (value) => value,
        ),
      },
    });
  }

  static ParsedDataBackup parse(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != _format ||
        decoded['version'] != _version) {
      throw const FormatException('Unsupported Raven backup file.');
    }

    final boxes = decoded['boxes'];
    if (boxes is! Map<String, dynamic> ||
        boxes.keys.toSet().difference(_boxNames.toSet()).isNotEmpty ||
        _boxNames.any((name) => !boxes.containsKey(name))) {
      throw const FormatException('Backup is missing app data.');
    }
    final localFiles = _decodeLocalFiles(decoded['localFiles']);

    final result = <String, Map<Object, Object?>>{
      MyBox.publishers: _decodeEntries<Publisher>(
        boxes[MyBox.publishers],
        (value) => Publisher.fromJson(_asStringMap(value)),
      ),
      MyBox.publisherSources: _decodeEntries<String>(
        boxes[MyBox.publisherSources],
        _asString,
      ),
      MyBox.savedArticles: _decodeEntries<HiveArticle>(
        boxes[MyBox.savedArticles],
        _decodeArticle,
      ),
      MyBox.bookmarkedArticles: _decodeEntries<HiveArticle>(
        boxes[MyBox.bookmarkedArticles],
        _decodeArticle,
      ),
      MyBox.userSubscriptions: _decodeEntries<UserSubscription>(
        boxes[MyBox.userSubscriptions],
        _decodeSubscription,
      ),
      MyBox.groups: _decodeEntries<Group>(boxes[MyBox.groups], _decodeGroup),
      MyBox.watches: _decodeEntries<Watch>(
        boxes[MyBox.watches],
        (value) => Watch.fromJson(_asStringMap(value)),
      ),
      MyBox.watchSources: _decodeEntries<String>(
        boxes[MyBox.watchSources],
        _asString,
      ),
      MyBox.userWatches: _decodeEntries<UserWatch>(
        boxes[MyBox.userWatches],
        _decodeUserWatch,
      ),
      MyBox.trends: _decodeEntries<Trends>(
        boxes[MyBox.trends],
        (value) => Trends.fromJson(_asStringMap(value)),
      ),
      MyBox.trendSources: _decodeEntries<dynamic>(
        boxes[MyBox.trendSources],
        _decodeDynamic,
      ),
      MyBox.settings: _decodeEntries<dynamic>(
        boxes[MyBox.settings],
        _decodeDynamic,
      ),
      MyBox.searchHistory: _decodeEntries<String>(
        boxes[MyBox.searchHistory],
        _asString,
      ),
      MyBox.bannedWords: _decodeEntries<String>(
        boxes[MyBox.bannedWords],
        _asString,
      ),
      MyBox.blockedWords: _decodeEntries<String>(
        boxes[MyBox.blockedWords],
        _asString,
      ),
    };

    if (result[MyBox.groups]!.isEmpty) {
      throw const FormatException('Backup must contain at least one group.');
    }
    if (result[MyBox.groups]!.entries.any(
      (entry) => (entry.value as Group).name != entry.key,
    )) {
      throw const FormatException('Backup contains an invalid group key.');
    }
    for (final uri in _localSourceUris(result)) {
      if (!localFiles.containsKey(uri)) {
        throw FormatException('Backup is missing the local source file $uri.');
      }
    }
    return ParsedDataBackup(boxes: result, localFiles: localFiles);
  }

  static Future<void> restore(ParsedDataBackup backup) async {
    final boxes = backup.boxes;
    final localFileUris = <String, String>{};
    for (final entry in backup.localFiles.entries) {
      localFileUris[entry.key] = await persistSourceFile(
        fileName: entry.value.name,
        bytes: entry.value.bytes,
      );
    }

    final settings = boxes[MyBox.settings]!;
    final runtimePath = Hive.box<dynamic>(MyBox.settings).get('temp-dir');
    if (runtimePath != null) settings['temp-dir'] = runtimePath;
    final publisherSources = _replaceLocalUris(
      boxes[MyBox.publisherSources]!,
      localFileUris,
    );
    final watchSources = _replaceLocalUris(
      boxes[MyBox.watchSources]!,
      localFileUris,
    );
    final trendSources = _replaceLocalUriKeys(
      boxes[MyBox.trendSources]!,
      localFileUris,
    );

    await _replace(
      Hive.box<Publisher>(MyBox.publishers),
      boxes[MyBox.publishers]!,
    );
    await _replace(Hive.box<String>(MyBox.publisherSources), publisherSources);
    await _replace(
      Hive.box<HiveArticle>(MyBox.savedArticles),
      boxes[MyBox.savedArticles]!,
    );
    await _replace(
      Hive.box<HiveArticle>(MyBox.bookmarkedArticles),
      boxes[MyBox.bookmarkedArticles]!,
    );
    await _replace(
      Hive.box<UserSubscription>(MyBox.userSubscriptions),
      boxes[MyBox.userSubscriptions]!,
    );
    await _replace(Hive.box<Group>(MyBox.groups), boxes[MyBox.groups]!);
    await _replace(Hive.box<Watch>(MyBox.watches), boxes[MyBox.watches]!);
    await _replace(Hive.box<String>(MyBox.watchSources), watchSources);
    await _replace(
      Hive.box<UserWatch>(MyBox.userWatches),
      boxes[MyBox.userWatches]!,
    );
    await _replace(Hive.box<Trends>(MyBox.trends), boxes[MyBox.trends]!);
    await _replace(Hive.box<dynamic>(MyBox.trendSources), trendSources);
    await _replace(Hive.box<dynamic>(MyBox.settings), settings);
    await _replace(
      Hive.box<String>(MyBox.searchHistory),
      boxes[MyBox.searchHistory]!,
    );
    await _replace(
      Hive.box<String>(MyBox.bannedWords),
      boxes[MyBox.bannedWords]!,
    );
    await _replace(
      Hive.box<String>(MyBox.blockedWords),
      boxes[MyBox.blockedWords]!,
    );
  }

  static List<Map<String, Object?>> _entries<T>(
    Box<T> box,
    Object? Function(T value) encode, {
    bool Function(dynamic key)? include,
  }) {
    return [
      for (final key in box.keys)
        if (include == null || include(key))
          {'key': key, 'value': encode(box.get(key) as T)},
    ];
  }

  static Map<Object, Object?> _decodeEntries<T>(
    Object? input,
    T Function(Object? value) decode,
  ) {
    if (input is! List) {
      throw const FormatException('Invalid backup box data.');
    }
    final entries = <Object, Object?>{};
    for (final entry in input) {
      if (entry is! Map ||
          !entry.containsKey('key') ||
          !entry.containsKey('value')) {
        throw const FormatException('Invalid backup entry.');
      }
      final key = entry['key'];
      if (key is! String && key is! num && key is! bool) {
        throw const FormatException('Invalid backup key.');
      }
      if (entries.containsKey(key)) {
        throw const FormatException('Backup contains duplicate keys.');
      }
      entries[key] = decode(entry['value']);
    }
    return entries;
  }

  static Future<void> _replace<T>(
    Box<T> box,
    Map<Object, Object?> entries,
  ) async {
    await box.clear();
    await box.putAll(entries.cast<Object, T>());
    await box.flush();
  }

  static Map<String, Object?> _encodeArticle(HiveArticle value) => {
    'article': value.article.toJson(),
    'time': value.time.toIso8601String(),
    'tags': value.tags.toList(),
    'internalTags': value.internalTags.toList(),
    'isFull': value.isFull,
  };

  static HiveArticle _decodeArticle(Object? value) {
    final json = _asStringMap(value);
    return HiveArticle(
      article: Article.fromJson(_asStringMap(json['article'])),
      time: DateTime.parse(_asString(json['time'])),
      tags: _asStringSet(json['tags']),
      internalTags: _asStringSet(json['internalTags']),
      isFull: json['isFull'] as bool,
    );
  }

  static Map<String, Object?> _encodeSubscription(UserSubscription value) => {
    'publisherId': value.publisherId,
    'category': value.category,
  };

  static UserSubscription _decodeSubscription(Object? value) {
    final json = _asStringMap(value);
    return UserSubscription(
      publisherId: _asString(json['publisherId']),
      category: _asStringMap(
        json['category'],
      ).map((key, value) => MapEntry(key, _asString(value))),
    );
  }

  static Map<String, Object?> _encodeUserWatch(UserWatch value) => {
    'watch': value.watch.toJson(),
    'url': value.url,
    'lastChecked': value.lastChecked.toIso8601String(),
    'sourceWatchKey': value.sourceWatchKey,
  };

  static UserWatch _decodeUserWatch(Object? value) {
    final json = _asStringMap(value);
    return UserWatch(
      watch: Watch.fromJson(_asStringMap(json['watch'])),
      url: _asString(json['url']),
      lastChecked: DateTime.parse(_asString(json['lastChecked'])),
      sourceWatchKey: _asString(json['sourceWatchKey']),
    );
  }

  static Map<String, Object?> _encodeGroup(Group value) => {
    'id': value.id,
    'iconId': value.iconId,
    'name': value.name,
    'subscriptions': value.subscriptions.map(_encodeSubscription).toList(),
    'watches': value.watches.map(_encodeUserWatch).toList(),
    'trends': value.trends.map((trend) => trend.toJson()).toList(),
    'themeName': value.themeName,
  };

  static Group _decodeGroup(Object? value) {
    final json = _asStringMap(value);
    return Group(
      id: _asString(json['id']),
      iconId: _asString(json['iconId']),
      name: _asString(json['name']),
      subscriptions: _asList(
        json['subscriptions'],
      ).map(_decodeSubscription).toSet(),
      watches: _asList(json['watches']).map(_decodeUserWatch).toSet(),
      trends: _asList(
        json['trends'],
      ).map((trend) => Trends.fromJson(_asStringMap(trend))).toSet(),
      themeName: json['themeName'] as String?,
    );
  }

  static Object? _encodeDynamic(Object? value) {
    if (value is Enum) return value.name;
    if (value is DateTime) {
      return {'_type': 'DateTime', 'value': value.toIso8601String()};
    }
    if (value is Trends) {
      return {'_type': 'Trends', 'value': value.toJson()};
    }
    if (value is Map) {
      return value.map((key, value) {
        if (key is! String) {
          throw const FormatException(
            'Cannot export a map with non-string keys.',
          );
        }
        return MapEntry(key, _encodeDynamic(value));
      });
    }
    if (value is Iterable) return value.map(_encodeDynamic).toList();
    return value;
  }

  static Object? _decodeDynamic(Object? value) {
    if (value is Map<String, dynamic>) {
      switch (value['_type']) {
        case 'DateTime':
          return DateTime.parse(_asString(value['value']));
        case 'Trends':
          return Trends.fromJson(_asStringMap(value['value']));
        default:
          return value.map(
            (key, value) => MapEntry(key, _decodeDynamic(value)),
          );
      }
    }
    if (value is List) {
      final decoded = value.map(_decodeDynamic).toList();
      if (decoded.isNotEmpty && decoded.every((item) => item is Trends)) {
        return decoded.cast<Trends>();
      }
      if (decoded.isNotEmpty && decoded.every((item) => item is DateTime)) {
        return decoded.cast<DateTime>();
      }
      return decoded;
    }
    return value;
  }

  static Future<Map<String, Object?>> _exportLocalFiles() async {
    final uris = <String>{};
    for (final value in Hive.box<String>(MyBox.publisherSources).values) {
      _addLocalUri(uris, value);
    }
    for (final value in Hive.box<String>(MyBox.watchSources).values) {
      _addLocalUri(uris, value);
    }
    for (final key in Hive.box<dynamic>(MyBox.trendSources).keys) {
      _addLocalUri(uris, key);
    }
    final files = <String, Object?>{};
    for (final uri in uris) {
      final file = File.fromUri(Uri.parse(uri));
      if (!await file.exists()) {
        throw FileSystemException(
          'A saved local source file is missing.',
          file.path,
        );
      }
      files[uri] = {
        'name': p.basename(file.path),
        'content': base64Encode(await file.readAsBytes()),
      };
    }
    return files;
  }

  static Map<String, LocalBackupFile> _decodeLocalFiles(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid local source file data.');
    }
    return value.map((uri, value) {
      if (Uri.tryParse(uri)?.scheme != 'file') {
        throw const FormatException('Invalid local source file URL.');
      }
      final file = _asStringMap(value);
      try {
        return MapEntry(
          uri,
          LocalBackupFile(
            name: _asString(file['name']),
            bytes: base64Decode(_asString(file['content'])),
          ),
        );
      } on FormatException {
        throw const FormatException('Invalid local source file content.');
      }
    });
  }

  static Set<String> _localSourceUris(Map<String, Map<Object, Object?>> boxes) {
    final uris = <String>{};
    for (final name in [MyBox.publisherSources, MyBox.watchSources]) {
      for (final value in boxes[name]!.values) {
        _addLocalUri(uris, value);
      }
    }
    for (final key in boxes[MyBox.trendSources]!.keys) {
      _addLocalUri(uris, key);
    }
    return uris;
  }

  static void _addLocalUri(Set<String> uris, Object? value) {
    if (value is String && Uri.tryParse(value)?.scheme == 'file') {
      uris.add(value);
    }
  }

  static Map<Object, Object?> _replaceLocalUris(
    Map<Object, Object?> source,
    Map<String, String> replacements,
  ) => {
    for (final entry in source.entries)
      entry.key: replacements[entry.value] ?? entry.value,
  };

  static Map<Object, Object?> _replaceLocalUriKeys(
    Map<Object, Object?> source,
    Map<String, String> replacements,
  ) => {
    for (final entry in source.entries)
      replacements[entry.key] ?? entry.key: entry.value,
  };

  static Map<String, dynamic> _asStringMap(Object? value) {
    if (value is! Map) {
      throw const FormatException('Expected an object in backup data.');
    }
    try {
      return Map<String, dynamic>.from(value);
    } on TypeError {
      throw const FormatException('Backup object contains invalid keys.');
    }
  }

  static List<Object?> _asList(Object? value) {
    if (value is! List) {
      throw const FormatException('Expected a list in backup data.');
    }
    return value.cast<Object?>();
  }

  static Set<String> _asStringSet(Object? value) =>
      _asList(value).map(_asString).toSet();

  static String _asString(Object? value) {
    if (value is! String) {
      throw const FormatException('Expected text in backup data.');
    }
    return value;
  }
}

class ParsedDataBackup {
  const ParsedDataBackup({required this.boxes, required this.localFiles});

  final Map<String, Map<Object, Object?>> boxes;
  final Map<String, LocalBackupFile> localFiles;
}

class LocalBackupFile {
  const LocalBackupFile({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;
}
