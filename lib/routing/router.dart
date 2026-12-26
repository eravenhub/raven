import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/bookmarks/ui/bookmarked_articles_page.dart';
import 'package:raven/features/feed/ui/feed_page.dart';
import 'package:raven/features/groups/ui/groups_page.dart';
import 'package:raven/features/groups/ui/group_details_page.dart';
import 'package:raven/features/main/ui/home_page.dart';
import 'package:raven/features/saved/ui/saved_articles_page.dart';
import 'package:raven/features/settings/ui/blocked_words.dart';
import 'package:raven/features/settings/ui/logs_page.dart';
import 'package:raven/features/settings/ui/settings_page.dart';
import 'package:raven/features/subscriptions/ui/category_page.dart';
import 'package:raven/features/subscriptions/ui/subscriptions_page.dart';
import 'package:raven/features/translation/ui/add_translator.dart';
import 'package:raven/features/watch/ui/watch_builder.dart';
import 'package:raven/features/watch/ui/watch_page.dart';
import 'package:raven/hive/boxes.dart';

import '../features/subscriptions/ui/add_rss_page.dart';
import 'routes.dart';

enum SlideDirection { right, left, up, down }

class RouteDetails {
  final String path;
  final String title;
  final IconData icon;
  final Widget? page;

  RouteDetails({
    required this.path,
    required this.title,
    required this.icon,
    required this.page,
  });
}

final routes = [
  RouteDetails(
    title: "Home",
    path: Routes.home,
    page: HomePage(),
    icon: Icons.home,
  ),
  RouteDetails(
    title: "Feed",
    path: Routes.feed,
    page: FeedPage(),
    icon: Icons.feed,
  ),
  RouteDetails(
    title: "Sources",
    path: Routes.subscriptions,
    page: SubscriptionsPage(),
    icon: Icons.favorite,
  ),
  RouteDetails(
    title: "Groups",
    path: Routes.groups,
    page: const GroupsPage(),
    icon: Icons.folder_special,
  ),
  RouteDetails(
    title: "Bookmarks",
    path: Routes.bookmarked,
    page: BookmarkedArticlesPage(),
    icon: Icons.bookmarks,
  ),
  RouteDetails(
    title: "Saved",
    path: Routes.saved,
    page: SavedArticlesPage(),
    icon: Icons.download_for_offline,
  ),
  RouteDetails(
    title: "Settings",
    path: Routes.settings,
    page: SettingsPage(),
    icon: Icons.settings_rounded,
  ),
];

final innerRoutes = [
  GoRoute(
    path: Routes.groupDetails,
    name: Routes.groupDetails,
    builder: (context, state) {
      return GroupDetailsPage(groupName: state.pathParameters['name']!);
    },
  ),
  GoRoute(
    path: Routes.publisher,
    name: Routes.publisher,
    builder: (context, state) {
      final publisherId = Uri.decodeComponent(
        state.uri.queryParameters['id'] ?? '',
      );
      var publisher = Hive.box<Publisher>(MyBox.publishers).values.firstWhere((
        element,
      ) {
        return element.id == publisherId;
      });
      return CategoryPage(
        publisher: publisher,
        groupName: state.uri.queryParameters['group'],
      );
    },
  ),
  GoRoute(
    path: Routes.watch,
    name: Routes.watch,
    builder: (context, state) {
      final watchKey = state.uri.queryParameters['id'] ?? '';
      final watch = Hive.box<Watch>(MyBox.watches).get(watchKey);
      if (watch == null) {
        throw StateError('Watch not found for key: $watchKey');
      }
      return WatchPage(watch: watch, watchKey: watchKey);
    },
  ),
  GoRoute(
    path: Routes.watchBuilder,
    name: Routes.watchBuilder,
    builder: (context, state) {
      final watchKey = state.uri.queryParameters['id'] ?? '';
      final watch = Hive.box<Watch>(MyBox.watches).get(watchKey);
      if (watch == null) {
        throw StateError('Watch not found for key: $watchKey');
      }
      return WatchBuilder(watch: watch, watchKey: watchKey);
    },
  ),
  GoRoute(
    path: Routes.logs,
    name: Routes.logs,
    builder: (context, state) {
      final sourceFilter = state.uri.queryParameters['source'];
      return LogsPage(sourceFilter: sourceFilter);
    },
  ),
  GoRoute(
    path: Routes.blockedWords,
    name: Routes.blockedWords,
    builder: (context, state) {
      return BlockedWordsPage();
    },
  ),
  GoRoute(
    path: Routes.libreTranslate,
    name: Routes.libreTranslate,
    builder: (context, state) {
      return LibreTranslatePage();
    },
  ),
  GoRoute(
    path: Routes.rss,
    name: Routes.rss,
    builder: (context, state) {
      return AddRssPage();
    },
  ),
];

final GoRouter router = GoRouter(
  initialLocation: Routes.home,
  routes:
      routes.map((route) {
        return GoRoute(
          path: route.path,
          pageBuilder: (context, state) {
            final page = route.path == Routes.subscriptions
                ? SubscriptionsPage(
                    initialTabIndex: state.uri.queryParameters['tab'] == 'watch'
                        ? 1
                        : 0,
                  )
                : route.page!;
            return state.slidePage(page);
          },
        );
      }).toList() +
      innerRoutes,
);

extension GoRouterStateExtension on GoRouterState {
  SlideRouteTransition slidePage(
    Widget child, {
    SlideDirection direction = SlideDirection.left,
  }) {
    return SlideRouteTransition(
      key: pageKey,
      child: child,
      direction: direction,
    );
  }
}

class SlideRouteTransition extends CustomTransitionPage<void> {
  SlideRouteTransition({
    required super.key,
    required super.child,
    SlideDirection direction = SlideDirection.left,
  }) : super(
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final curve = CurvedAnimation(
             parent: animation,
             curve: Curves.easeInOut,
           );

           Offset begin;
           switch (direction) {
             case SlideDirection.right:
               begin = const Offset(-1.0, 0.0);
               break;
             case SlideDirection.left:
               begin = const Offset(1.0, 0.0);
               break;
             case SlideDirection.up:
               begin = const Offset(0.0, 1.0);
               break;
             case SlideDirection.down:
               begin = const Offset(0.0, -1.0);
               break;
           }
           final tween = Tween(begin: begin, end: Offset.zero);
           final offsetAnimation = tween.animate(curve);

           return SlideTransition(position: offsetAnimation, child: child);
         },
       );
}
