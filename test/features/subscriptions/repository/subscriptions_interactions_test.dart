import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/subscriptions/repository/subscriptions_interactions.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/hive/hive_adapters.dart';

void main() {
  late Directory tempDirectory;
  late Box<UserSubscription> subscriptions;
  late Publisher publisher;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'raven-subscription-interactions-test',
    );
    Hive.init(tempDirectory.path);
    Hive.registerAdapters();
    Hive.registerAdapter(UserSubscriptionAdapter());
    subscriptions = await Hive.openBox<UserSubscription>(
      MyBox.userSubscriptions,
    );
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  setUp(() async {
    await subscriptions.clear();
    publisher = Publisher(
      id: 'publisher-id',
      name: 'Publisher',
      homePage: 'https://example.org',
      hasSearchSupport: false,
      hasCustomSupport: true,
      iconUrl: '',
      siteCategories: const ['world'],
    );
  });

  test('subscription helpers add, detect, and remove categories', () async {
    const category = MapEntry('category', 'world');

    expect(isUserSubscribed(publisher, category), isFalse);
    addUserSubscription(publisher, category);
    expect(isUserSubscribed(publisher, category), isTrue);
    expect(subscriptions.values.single.category, {'category': 'world'});

    addUserSubscription(publisher, category);
    expect(subscriptions.length, 1);

    removeUserSubscription(publisher, category);
    expect(isUserSubscribed(publisher, category), isFalse);
  });

  test('subscription keys include publisher and category', () {
    const category = MapEntry('category', 'technology');

    expect(
      userSubscriptionKey(publisher, category),
      'publisher-idtechnology',
    );
  });
}
