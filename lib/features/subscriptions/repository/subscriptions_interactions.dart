import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/hive/boxes.dart';

String userSubscriptionKey(Publisher publisher, MapEntry category) {
  return publisher.id + category.value;
}

void addUserSubscription(Publisher publisher, MapEntry category) {
  var key = userSubscriptionKey(publisher, category);
  if (Hive.box<UserSubscription>(MyBox.userSubscriptions).containsKey(key)) {
    return;
  }
  Hive.box<UserSubscription>(MyBox.userSubscriptions).put(
    key,
    UserSubscription(
      publisherId: publisher.id,
      category: {category.key: category.value},
    ),
  );
}

bool isUserSubscribed(Publisher publisher, MapEntry category) {
  var key = userSubscriptionKey(publisher, category);
  return Hive.box<UserSubscription>(MyBox.userSubscriptions).containsKey(key);
}

void removeUserSubscription(Publisher publisher, MapEntry category) {
  var key = userSubscriptionKey(publisher, category);
  if (Hive.box<UserSubscription>(MyBox.userSubscriptions).containsKey(key)) {
    Hive.box<UserSubscription>(MyBox.userSubscriptions).delete(key);
  }
}