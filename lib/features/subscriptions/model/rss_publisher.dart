import 'package:klaws/model/publisher/publisher.dart';

class RssPublisher extends Publisher {
  RssPublisher({
    required super.id,
    required super.name,
    required super.homePage,
    required super.hasSearchSupport,
    required super.hasCustomSupport,
    required super.iconUrl,
    required super.siteCategories,
  });
}
