import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/hive/boxes.dart';

class SearchSuggestions extends ConsumerWidget {
  final String query;
  final SearchDelegate delegate;

  SearchSuggestions({required this.query, required this.delegate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var suggestions = ref.watch(
      fetchSearchEngineSuggestionsProvider(query: query),
    );
    var trends = ref.watch(fetchTrendsProvider);
    var history = AsyncValue.data(
      Hive.box<String>(MyBox.searchHistory).values.toList(),
    );

    return Scaffold(
      body: query.isEmpty
          ? ListView(
              children: [
                itemListBuilder(context, history, Icons.history_rounded),
                itemListBuilder(context, trends, Icons.trending_up_rounded),
              ],
            )
          : ListView(
              children: [
                itemListBuilder(context, suggestions, Icons.search_rounded),
              ],
            ),
    );
  }

  Widget itemListBuilder(
    BuildContext context,
    AsyncValue<List<String>> itemType,
    IconData icon, {
    bool isHistory = false,
  }) {
    return itemType.when(
      data: (data) {
        return Flex(
          direction: Axis.vertical,
          children: data.map((e) {
            final item = Align(
              alignment: AlignmentGeometry.centerStart,
              child: InkWell(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.small),
                  child: ListTile(
                    leading: Icon(icon),
                    title: Text(e),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                onTap: () {
                  delegate.query = e;
                  delegate.showResults(context);
                },
              ),
            );
            if (!isHistory) return item;

            return Dismissible(
              key: ValueKey('history:$e'),
              background: _deleteBackground(Alignment.centerLeft),
              secondaryBackground: _deleteBackground(Alignment.centerRight),
              onDismissed: (_) {
                final historyBox = Hive.box<String>(MyBox.searchHistory);
                final keys = historyBox.keys
                    .where((key) => historyBox.get(key) == e)
                    .toList();
                historyBox.deleteAll(keys);
              },
              child: item,
            );
          }).toList(),
        );
      },
      error: (error, stackTrace) {
        AppLogger.error(
          'Failed to load search suggestions',
          source: 'search',
          error: error,
          stackTrace: stackTrace,
        );
        return Text(error.toString());
      },
      loading: () {
        return LinearProgressIndicator();
      },
    );
  }

  Widget _deleteBackground(Alignment alignment) {
    return Container(
      color: Colors.red,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xLarge),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}
