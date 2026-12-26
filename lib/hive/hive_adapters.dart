import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/article.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/watch/model/user_watch.dart';

@GenerateAdapters(
  [
    AdapterSpec<HiveArticle>(),
    AdapterSpec<UserSubscription>(),
    AdapterSpec<UserWatch>(),
    AdapterSpec<Group>(),
  ],
  reservedTypeIds: {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20},
)
part 'hive_adapters.g.dart';
