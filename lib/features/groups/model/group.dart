import 'dart:math';

import 'package:klaws/model/trend/trends.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/watch/model/user_watch.dart';

String generateGroupId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

class Group {
  final String id;
  final String iconId;
  final String name;
  final Set<UserSubscription> subscriptions;
  final Set<UserWatch> watches;
  final Set<Trends> trends;
  final String? themeName;

  Group({
    String? id,
    required this.iconId,
    required this.name,
    required this.subscriptions,
    required this.watches,
    required this.trends,
    required this.themeName,
  }) : id = id ?? generateGroupId();
}
