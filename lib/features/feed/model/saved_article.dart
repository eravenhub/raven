import 'package:klaws/model/publisher/article.dart';

class HiveArticle {
  final Article article;
  final DateTime time;
  final Set<String> tags;
  final Set<String> internalTags;
  final bool isFull;

  const HiveArticle({
    required this.article,
    required this.time,
    required this.tags,
    required this.internalTags,
    required this.isFull,
  });

}
