import 'package:klaws/model/watch/watch.dart';

class UserWatch {
  final Watch watch;
  final String url;
  final DateTime lastChecked;
  final String sourceWatchKey;

  UserWatch({
    required this.watch,
    required this.url,
    required this.lastChecked,
    this.sourceWatchKey = '',
  });

  String get storageKey =>
      sourceWatchKey.isEmpty ? watch.id + url : sourceWatchKey + url;
}
