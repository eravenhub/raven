import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/widgets/article_card.dart';
import 'package:raven/hive/boxes.dart';

class SearchResults extends ConsumerWidget {
  final String query;

  SearchResults({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // todo add articles from subbed providers
    Box<String> searchHistory = Hive.box<String>(MyBox.searchHistory);
    if (!searchHistory.values.map((e) => e.toLowerCase()).contains(query)) {
      searchHistory.add(query);
    }
    var values = ref.watch(fetchSearchEngineArticlesProvider(query: query));
    return Scaffold(
      // appBar: AppBar(
      //   title: ListTile(
      //     title: Text(query),
      //     subtitle: Text("Search Results"),
      //   )
      // ),
      body: values.when(
        data: (data) {
          return ListView(
            children: data.map((e) => ArticleCard(article: e)).toList(),
          );
        },
        error: (error, stackTrace) {
          AppLogger.error(
            'Failed to load search results',
            source: 'search',
            error: error,
            stackTrace: stackTrace,
          );
          return Text(error.toString());
        },
        loading: () {
          return LinearProgressIndicator();
        },
      ),
    );
  }
}
