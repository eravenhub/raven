import 'package:dynamic_color/dynamic_color.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/hive/hive_registrar.g.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:klaws/util/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/settings/repository/themes/_list.dart';
import 'package:raven/features/subscriptions/repository/source_refresh.dart';
import 'package:raven/features/settings/model/options.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/group_interactions.dart'
    as group_interactions;
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/hive/hive_adapters.dart';
import 'package:raven/routing/router.dart';

import 'features/feed/model/saved_article.dart';
import 'features/settings/repository/notifiers.dart';
import 'features/watch/model/user_watch.dart';
import 'hive/boxes.dart';

Future<void> main() async {
  await Hive.initFlutter();
  await Hive.openBox<String>(MyBox.logs);
  KlawLogger.sink =
      ({required level, required source, required message, error, stackTrace}) {
        final appLevel = switch (level) {
          KlawLogLevel.debug => AppLogLevel.debug,
          KlawLogLevel.info => AppLogLevel.info,
          KlawLogLevel.warning => AppLogLevel.warning,
          KlawLogLevel.error => AppLogLevel.error,
        };
        AppLogger.log(
          appLevel,
          message,
          source: source,
          error: error,
          stackTrace: stackTrace,
        );
      };
  Hive.registerAdapters();
  Hive.registerAdapter(HiveArticleAdapter());
  Hive.registerAdapter(UserSubscriptionAdapter());
  Hive.registerAdapter(UserWatchAdapter());
  Hive.registerAdapter(GroupAdapter());
  await Hive.openBox<Publisher>(MyBox.publishers);
  await Hive.openBox<String>(MyBox.publisherSources);
  await Hive.openBox<Watch>(MyBox.watches);
  await Hive.openBox<String>(MyBox.watchSources);
  await Hive.openBox<HiveArticle>(MyBox.savedArticles);
  await Hive.openBox<HiveArticle>(MyBox.bookmarkedArticles);
  await Hive.openBox<UserSubscription>(MyBox.userSubscriptions);
  await Hive.openBox<UserWatch>(MyBox.userWatches);
  await Hive.openBox<Trends>(MyBox.trends);
  await Hive.openBox<dynamic>(MyBox.trendSources);
  await Hive.openBox(MyBox.settings);
  await Hive.openBox<String>(MyBox.searchHistory);
  await Hive.openBox<String>(MyBox.bannedWords);
  await Hive.openBox<String>(MyBox.blockedWords);
  await Hive.openBox<dynamic>(MyBox.sourceRefreshes);
  final groupsBox = await Hive.openBox<Group>(MyBox.groups);
  await Hive.box(
    MyBox.settings,
  ).put("temp-dir", (await getTemporaryDirectory()).path);
  if (groupsBox.values.isEmpty) {
    final defaultGroup = Group(
      name: "Default",
      subscriptions: {},
      watches: {},
      iconId: 'rss_feed',
      trends: {},
      themeName: null,
    );
    await groupsBox.put(defaultGroup.name, defaultGroup);
  }

  var isSettingsInit = Hive.box(MyBox.settings).get("init");
  if (isSettingsInit == null) {
    Settings().init();
  }

  final savedDefaultName = Settings().get(Settings.defaultGroup);
  final defaultGroup = savedDefaultName is String
      ? groupsBox.get(savedDefaultName) ?? groupsBox.values.first
      : groupsBox.values.first;
  if (savedDefaultName != defaultGroup.name) {
    await Hive.box(
      MyBox.settings,
    ).put(Settings.defaultGroup, defaultGroup.name);
  }
  await group_interactions.loadGroupData(defaultGroup);

  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  static const appTitle = '';

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Settings().get(Settings.publisherUpdateMode) ==
          PublisherUpdateMode.onLaunch.name) {
        _refreshSources();
      }
    });
  }

  Future<void> _refreshSources() async {
    try {
      final _ = await ref.refresh(sourceRefreshProvider.future);
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not refresh sources on app launch',
        source: 'sources',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var notifier = ref.watch(settingsNotifier);
    final activeGroup = ref.watch(activeGroupProvider);
    final themeName = effectiveThemeName(
      groupTheme: activeGroup?.themeName,
      globalTheme: notifier.get(Settings.theme).toString(),
    );
    final fontName = switch (notifier.get(Settings.fontFamily)) {
      'inter' => 'Inter',
      'openSans' => 'Open Sans',
      'merriweather' => 'Merriweather',
      _ => null,
    };
    final fontFamily = fontName == null
        ? null
        : GoogleFonts.getFont(fontName).fontFamily ?? fontName;
    final appearanceMode = switch (notifier.get(Settings.appearanceMode)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final lightThemes = themes(
          brightness: Brightness.light,
          dynamicSeedColor: lightDynamic?.primary,
          fontFamily: fontFamily,
        );
        final darkThemes = themes(
          brightness: Brightness.dark,
          dynamicSeedColor: darkDynamic?.primary,
          fontFamily: fontFamily,
        );
        final lightTheme = _clipCardContents(lightThemes[themeName]!);
        final darkTheme = _clipCardContents(darkThemes[themeName]!);
        return MaterialApp.router(
          title: MyApp.appTitle,
          routerConfig: router,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: appearanceMode,
        );
      },
    );
  }
}

ThemeData _clipCardContents(ThemeData theme) {
  return theme.copyWith(
    cardTheme: theme.cardTheme.copyWith(clipBehavior: Clip.antiAlias),
  );
}
