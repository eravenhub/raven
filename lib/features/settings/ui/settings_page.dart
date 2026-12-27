import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:raven/features/bookmarks/repository/bookmarks_provider.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/common/ui/widgets/alert_dialog.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/saved/repository/saved_provider.dart';
import 'package:raven/features/settings/repository/data_backup.dart';
import 'package:raven/features/settings/model/options.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/settings/repository/notifiers.dart';
import 'package:raven/features/settings/repository/providers.dart';
import 'package:raven/features/settings/repository/themes/_list.dart';
import 'package:raven/features/subscriptions/repository/source_refresh.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/routing/routes.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _updatingSources = false;
  bool _processingBackup = false;

  Future<void> _exportBackup() async {
    if (_processingBackup) return;
    setState(() {
      _processingBackup = true;
    });
    try {
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/raven-backup-${DateTime.now().millisecondsSinceEpoch}.json',
      );
      await file.writeAsString(await DataBackup.create(), flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          subject: 'Raven data backup',
        ),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not export app data',
        source: 'backup',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export data: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingBackup = false;
        });
      }
    }
  }

  Future<void> _importBackup() async {
    if (_processingBackup) return;
    setState(() {
      _processingBackup = true;
    });
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          const XTypeGroup(label: 'Raven backup', extensions: ['json']),
        ],
      );
      if (file == null || !mounted) return;
      final backup = DataBackup.parse(await file.readAsString());
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Restore backup?'),
          content: const Text(
            'This replaces your current settings, groups, subscriptions, '
            'saved articles, bookmarks, and other app data.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Restore'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      await DataBackup.restore(backup);
      ref.read(publisherNotifierProvider.notifier).refresh();
      ref.read(watchesNotifierProvider.notifier).refresh();
      ref.read(trendsNotifierProvider.notifier).refresh();
      ref.read(groupsNotifierProvider.notifier).refresh();
      ref.invalidate(settingsNotifier);
      ref.invalidate(savedArticlesProvider);
      ref.invalidate(bookmarkedArticlesProvider);
      ref.invalidate(blockedWordsProvider);

      final groups = Hive.box<Group>(MyBox.groups);
      final settingsBox = Hive.box<dynamic>(MyBox.settings);
      final requestedGroup = settingsBox.get(Settings.selectedGroup);
      final activeGroup = groups.get(requestedGroup) ?? groups.values.first;
      await settingsBox.put(Settings.selectedGroup, activeGroup.name);
      final defaultGroup = settingsBox.get(Settings.defaultGroup);
      if (!groups.containsKey(defaultGroup)) {
        await settingsBox.put(Settings.defaultGroup, activeGroup.name);
      }
      ref.invalidate(defaultGroupNameProvider);
      ref.read(activeGroupProvider.notifier).select(activeGroup);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Backup restored.')));
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not import app data',
        source: 'backup',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not restore data: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingBackup = false;
        });
      }
    }
  }

  Future<void> _updateSources() async {
    setState(() {
      _updatingSources = true;
    });
    try {
      final result = await ref.refresh(sourceRefreshProvider.future);
      if (mounted && result.total == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No saved source URLs to update.')),
        );
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Could not manually refresh sources',
        source: 'sources',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update sources: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingSources = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var notifier = ref.watch(settingsNotifier);
    final settings = Settings();
    final items = [
      Card(
        child: Flex(
          direction: Axis.vertical,
          children: [
            ListTile(
              title: Text("Appearance"),
              visualDensity: VisualDensity(
                vertical: VisualDensity.minimumDensity,
              ),
            ),
            ListTile(
              title: const Text("Theme"),
              subtitle: Text(notifier.get(Settings.theme).toString()),
              leading: const Icon(Icons.palette_outlined),
              onTap: () async {
                final selected = await showSelectionDialog(
                  context,
                  "Theme",
                  themes().keys.toList(),
                );
                if (selected == null) return;
                settings.put(Settings.theme, selected);
                ref.invalidate(settingsNotifier);
              },
            ),
            ListTile(
              title: const Text("Theme mode"),
              subtitle: Text(switch (notifier.get(Settings.appearanceMode)) {
                'light' => "Light",
                'dark' => "Dark",
                _ => "Follow system",
              }),
              leading: const Icon(Icons.brightness_6_rounded),
              onTap: () async {
                final selected = await showSelectionDialog(
                  context,
                  "Theme mode",
                  ["Follow system", "Light", "Dark"],
                );
                if (selected == null) return;
                final mode = switch (selected) {
                  "Light" => AppearanceMode.light,
                  "Dark" => AppearanceMode.dark,
                  _ => AppearanceMode.system,
                };
                settings.put(Settings.appearanceMode, mode.name);
                ref.invalidate(settingsNotifier);
              },
            ),
            ListTile(
              title: const Text("Font"),
              subtitle: Text(switch (notifier.get(Settings.fontFamily)) {
                'inter' => 'Inter',
                'openSans' => 'Open Sans',
                'merriweather' => 'Merriweather',
                _ => 'System default',
              }),
              leading: const Icon(Icons.font_download_rounded),
              onTap: () async {
                final selected = await showSelectionDialog(context, "Font", [
                  "System default",
                  "Inter",
                  "Open Sans",
                  "Merriweather",
                ]);
                if (selected == null) return;
                final font = switch (selected) {
                  "Inter" => AppFont.inter,
                  "Open Sans" => AppFont.openSans,
                  "Merriweather" => AppFont.merriweather,
                  _ => AppFont.system,
                };
                settings.put(Settings.fontFamily, font.name);
                ref.invalidate(settingsNotifier);
              },
            ),
          ],
        ),
      ),
      Card(
        child: Flex(
          direction: Axis.vertical,
          children: [
            ListTile(
              title: Text("Content"),
              visualDensity: VisualDensity(
                vertical: VisualDensity.minimumDensity,
              ),
            ),
            ListTile(
              title: Text("Search results provider"),
              subtitle: Text(switch (notifier.get(
                Settings.searchResultsProvider,
              )) {
                'searxng' => 'SearXNG',
                'none' => 'None',
                _ => 'DuckDuckGo',
              }),
              leading: Icon(Icons.manage_search_rounded),
              onTap: () async {
                final selected = await showSelectionDialog(
                  context,
                  "Search results provider",
                  ["DuckDuckGo", "SearXNG", "None"],
                );
                if (selected == null) return;
                final provider = switch (selected) {
                  'SearXNG' => SearchResultsProvider.searxng,
                  'None' => SearchResultsProvider.none,
                  _ => SearchResultsProvider.duckduckgo,
                };
                settings.put(Settings.searchResultsProvider, provider.name);
                ref.invalidate(settingsNotifier);
              },
            ),
            ListTile(
              title: const Text("Source updates"),
              subtitle: Text(
                notifier.get(Settings.publisherUpdateMode) ==
                        PublisherUpdateMode.manual.name
                    ? "Manually"
                    : "On app launch",
              ),
              leading: const Icon(Icons.sync_rounded),
              onTap: () async {
                final selected = await showSelectionDialog(
                  context,
                  "Source updates",
                  ["On app launch", "Manually"],
                );
                if (selected == null) return;
                final mode = selected == "Manually"
                    ? PublisherUpdateMode.manual
                    : PublisherUpdateMode.onLaunch;
                settings.put(Settings.publisherUpdateMode, mode.name);
                ref.invalidate(settingsNotifier);
              },
            ),
            if (notifier.get(Settings.publisherUpdateMode) ==
                PublisherUpdateMode.manual.name)
              ListTile(
                title: const Text("Update sources now"),
                subtitle: const Text("Fetch saved source definitions"),
                leading: const Icon(Icons.refresh_rounded),
                trailing: _updatingSources
                    ? const SizedBox(
                        width: AppSizes.smallProgressIndicator,
                        height: AppSizes.smallProgressIndicator,
                        child: CircularProgressIndicator(
                          strokeWidth: AppSizes.progressStroke,
                        ),
                      )
                    : null,
                enabled: !_updatingSources,
                onTap: _updatingSources ? null : _updateSources,
              ),
            if (notifier.get(Settings.searchResultsProvider) ==
                SearchResultsProvider.searxng.name)
              ListTile(
                title: Text("SearXNG instance URL"),
                subtitle: Text(
                  (notifier.get(Settings.searxngInstance) as String).isEmpty
                      ? "Not configured"
                      : notifier.get(Settings.searxngInstance) as String,
                ),
                leading: Icon(Icons.dns_rounded),
                onTap: () async {
                  final controller = TextEditingController(
                    text: notifier.get(Settings.searxngInstance) as String,
                  );
                  final value = await showDialog<String>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text("SearXNG instance URL"),
                      content: TextField(
                        controller: controller,
                        keyboardType: TextInputType.url,
                        decoration: InputDecoration(
                          hintText: "https://searx.example.org",
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, controller.text.trim()),
                          child: Text("Save"),
                        ),
                      ],
                    ),
                  );
                  controller.dispose();
                  if (value == null || !context.mounted) return;
                  final uri = Uri.tryParse(value);
                  if (uri == null ||
                      !uri.hasAuthority ||
                      (uri.scheme != 'http' && uri.scheme != 'https')) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Enter a valid HTTP or HTTPS instance URL.",
                        ),
                      ),
                    );
                    return;
                  }
                  settings.put(Settings.searxngInstance, value);
                  ref.invalidate(settingsNotifier);
                },
              ),
            SwitchListTile(
              title: Text("Keep search history"),
              secondary: Icon(Icons.history_rounded),
              value: notifier.get(Settings.keepSearchHistory),
              onChanged: (bool? value) async {
                settings.put(Settings.keepSearchHistory, value);
                ref.invalidate(settingsNotifier);
                if (value != null && !value) {
                  await Hive.box<String>(MyBox.searchHistory).clear();
                  await Hive.box<String>(MyBox.searchHistory).flush();
                }
              },
            ),
            SwitchListTile(
              title: Text("Show images"),
              secondary: Icon(Icons.image),
              value: notifier.get(Settings.showImages),
              onChanged: (bool? value) {
                settings.put(Settings.showImages, value);
                ref.invalidate(settingsNotifier);
              },
            ),
            SwitchListTile(
              title: Text("Cache requests"),
              secondary: Icon(Icons.cached_rounded),
              value: notifier.get(Settings.cacheRequests),
              onChanged: (bool? value) {
                settings.put(Settings.cacheRequests, value);
                ref.invalidate(settingsNotifier);
              },
            ),
            ListTile(
              title: Text("Favicons Provider"),
              subtitle: Text(switch (notifier.get(Settings.faviconsProvider)) {
                'google' => 'Google',
                'duckduckgo' => 'DuckDuckGo',
                'twentyIcons' => 'Twenty Icons',
                _ => 'Favicon.is',
              }),
              leading: Icon(Icons.star_rate_rounded),
              onTap: () async {
                final selected = await showSelectionDialog(
                  context,
                  "Favicons Provider",
                  ["Favicon.is", "Google", "DuckDuckGo", "Twenty Icons"],
                );
                if (selected == null) return;
                final provider = switch (selected) {
                  'Google' => FaviconProvider.google,
                  'DuckDuckGo' => FaviconProvider.duckduckgo,
                  'Twenty Icons' => FaviconProvider.twentyIcons,
                  _ => FaviconProvider.faviconis,
                };
                settings.put(Settings.faviconsProvider, provider.name);
                ref.invalidate(settingsNotifier);
              },
            ),
          ],
        ),
      ),
      Card(
        child: Flex(
          direction: Axis.vertical,
          children: [
            ListTile(
              title: Text("Integrations"),
              visualDensity: VisualDensity(
                vertical: VisualDensity.minimumDensity,
              ),
            ),
            SwitchListTile(
              title: Text("LibreTranslate"),
              subtitle: Text("Translate article content"),
              secondary: Icon(Icons.translate_rounded),
              value: notifier.get(Settings.libreTranslateEnabled),
              onChanged: (value) async {
                if (value) {
                  var push = await context.push(Routes.libreTranslate);
                  if (push == true) {
                    ref.invalidate(settingsNotifier);
                  }
                } else {
                  notifier.put(Settings.libreTranslateEnabled, false);
                  ref.invalidate(settingsNotifier);
                }
              },
            ),
          ],
        ),
      ),
      Card(
        child: Column(
          children: [
            const ListTile(
              title: Text('Data'),
              visualDensity: VisualDensity(
                vertical: VisualDensity.minimumDensity,
              ),
            ),
            ListTile(
              title: const Text('Export app data'),
              subtitle: const Text('Share settings, saved data, and sources'),
              leading: const Icon(Icons.upload_file_rounded),
              trailing: _processingBackup
                  ? const SizedBox(
                      width: AppSizes.smallProgressIndicator,
                      height: AppSizes.smallProgressIndicator,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.progressStroke,
                      ),
                    )
                  : null,
              enabled: !_processingBackup,
              onTap: _processingBackup ? null : _exportBackup,
            ),
            ListTile(
              title: const Text('Import app data'),
              subtitle: const Text('Restore from a Raven JSON backup'),
              leading: const Icon(Icons.download_rounded),
              enabled: !_processingBackup,
              onTap: _processingBackup ? null : _importBackup,
            ),
          ],
        ),
      ),
      Card(
        child: Flex(
          direction: Axis.vertical,
          children: [
            ListTile(
              title: Text("Raven"),
              subtitle: Text("v1.0.0"),
              trailing: Icon(Icons.android),
              visualDensity: VisualDensity(
                vertical: VisualDensity.minimumDensity,
              ),
            ),
            ListTile(
              title: Text("Show app logs"),
              leading: Icon(Icons.feed),
              onTap: () => context.push(Routes.logs),
            ),
            ListTile(
              title: Text("Show network logs"),
              leading: Icon(Icons.compare_arrows_rounded),
              onTap: () => context.push('${Routes.logs}?source=network'),
            ),
            AboutListTile(
              child: Text("Open Source Licences"),
              icon: Icon(Icons.copyright),
            ),
            ListTile(title: Text("Contribute"), leading: Icon(Icons.code),
            onTap: () async {
              var url = Uri.parse('https://github.com/eravenhub/raven');
              if (!await launchUrl(url)) {
                AppLogger.error('Could not launch examples URL', source: 'settings');
                throw Exception('Could not launch $url');
              }
            }),
          ],
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text("Settings")),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.large),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return items[index];
        },
      ),
    );
  }
}
