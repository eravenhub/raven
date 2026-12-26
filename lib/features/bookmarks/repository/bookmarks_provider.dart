import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:raven/features/feed/model/saved_article.dart';
import 'package:raven/hive/boxes.dart';


class BookmarkedArticlesNotifier extends Notifier<List<HiveArticle>> {
  late Box<HiveArticle> _box;

  @override
  List<HiveArticle> build() {
    _box = Hive.box<HiveArticle>(MyBox.bookmarkedArticles);
    _box.listenable().addListener(_onBoxChanged);
    return _loadArticles();
  }

  List<HiveArticle> _loadArticles() {
    final articles = _box.values.toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    return articles;
  }

  void _onBoxChanged() {
    state = _loadArticles();
  }

  Future<void> deleteArticle(String url) async {
    await _box.delete(url);
  }
}

final bookmarkedArticlesProvider =
NotifierProvider<BookmarkedArticlesNotifier, List<HiveArticle>>(
  BookmarkedArticlesNotifier.new,
);

