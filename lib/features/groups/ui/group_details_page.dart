import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/common/ui/publisher.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/groups/ui/group_icons.dart';
import 'package:raven/features/settings/repository/themes/_list.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';
import 'package:raven/routing/routes.dart';

class GroupDetailsPage extends ConsumerStatefulWidget {
  const GroupDetailsPage({required this.groupName, super.key});

  final String groupName;

  @override
  ConsumerState<GroupDetailsPage> createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends ConsumerState<GroupDetailsPage> {
  late final TextEditingController _nameController;
  late String _iconId;
  late String _themeName;
  var _selectedTab = 0;
  var _isSaving = false;
  final Set<Trends> _updatingTrends = {};

  @override
  void initState() {
    super.initState();
    final group = _findGroup();
    _nameController = TextEditingController(
      text: group?.name ?? widget.groupName,
    );
    _iconId = groupIcons.containsKey(group?.iconId)
        ? group!.iconId
        : groupIcons.keys.first;
    final savedTheme = group?.themeName;
    _themeName = savedTheme != null
        ? canonicalThemeName(savedTheme, fallback: 'Material You')
        : '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Group? _findGroup() {
    for (final group in ref.read(groupsNotifierProvider)) {
      if (group.name == widget.groupName) return group;
    }
    return null;
  }

  Future<void> _saveAppearance(Group group) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Enter a group name.');
      return;
    }
    final existingGroup = ref
        .read(groupsNotifierProvider)
        .where((savedGroup) => savedGroup.name == name)
        .firstOrNull;
    if (existingGroup != null && existingGroup.name != group.name) {
      _showMessage('A group named "$name" already exists.');
      return;
    }

    setState(() => _isSaving = true);
    final updatedGroup = Group(
      id: group.id,
      iconId: _iconId,
      name: name,
      subscriptions: group.subscriptions,
      watches: group.watches,
      trends: group.trends,
      themeName: _themeName.isEmpty ? null : _themeName,
    );
    try {
      await ref
          .read(groupsNotifierProvider.notifier)
          .renameGroup(group.name, updatedGroup);
      if (!mounted) return;
      if (name != widget.groupName) {
        context.pushReplacementNamed(
          Routes.groupDetails,
          pathParameters: {'name': name},
        );
      } else {
        _showMessage('Appearance saved.');
      }
    } catch (error) {
      if (mounted) _showMessage('Could not save appearance: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _removeSubscription(
    Group group,
    UserSubscription subscription,
  ) async {
    try {
      await ref
          .read(groupsNotifierProvider.notifier)
          .removeSubscription(group.name, subscription);
    } catch (error) {
      if (mounted) _showMessage('Could not unsubscribe: $error');
    }
  }

  Future<void> _removeWatch(Group group, UserWatch watch) async {
    try {
      await ref
          .read(groupsNotifierProvider.notifier)
          .removeWatch(group.name, watch);
    } catch (error) {
      if (mounted) _showMessage('Could not unsubscribe from watch: $error');
    }
  }

  Future<void> _setTrendSelected(
    Group group,
    Trends trend,
    bool selected,
  ) async {
    setState(() => _updatingTrends.add(trend));
    try {
      final groupsNotifier = ref.read(groupsNotifierProvider.notifier);
      if (selected) {
        await groupsNotifier.addTrend(group.name, trend);
      } else {
        await groupsNotifier.removeTrend(group.name, trend);
      }
    } catch (error) {
      if (mounted) _showMessage('Could not update trend: $error');
    } finally {
      if (mounted) setState(() => _updatingTrends.remove(trend));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(groupsNotifierProvider);
    final trends = ref.watch(trendsNotifierProvider);
    Group? group;
    for (final candidate in groups) {
      if (candidate.name == widget.groupName) {
        group = candidate;
        break;
      }
    }

    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group')),
        body: const Center(child: Text('This group no longer exists.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildAppearanceTab(group),
          _buildSubscriptionsTab(group),
          _buildWatchesTab(group),
          _buildTrendsTab(group, trends),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.palette_outlined),
            selectedIcon: Icon(Icons.palette),
            label: 'Appearance',
          ),
          NavigationDestination(
            icon: Icon(Icons.subscriptions_outlined),
            selectedIcon: Icon(Icons.subscriptions),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.visibility_outlined),
            selectedIcon: Icon(Icons.visibility),
            label: 'Watches',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up_outlined),
            selectedIcon: Icon(Icons.trending_up),
            label: 'Trends',
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceTab(Group group) {
    final themeNames = themes().keys.toList();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.large),
      children: [
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Group name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: AppSpacing.xxLarge),
        Text('Icon', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.small),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final entry in groupIcons.entries)
              Tooltip(
                message: entry.key.replaceAll('_', ' '),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.medium),
                  onTap: () => setState(() => _iconId = entry.key),
                  child: Container(
                    margin: const EdgeInsets.all(AppSpacing.xSmall),
                    decoration: BoxDecoration(
                      color: _iconId == entry.key
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      borderRadius: BorderRadius.circular(AppRadii.medium),
                      border: Border.all(
                        color: _iconId == entry.key
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Icon(entry.value),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxLarge),
        DropdownButtonFormField<String>(
          initialValue: _themeName,
          decoration: const InputDecoration(
            labelText: 'Theme',
            helperText: 'Use the global theme unless this group needs its own.',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: '', child: Text('Use global theme')),
            for (final themeName in themeNames)
              DropdownMenuItem(value: themeName, child: Text(themeName)),
          ],
          onChanged: (themeName) {
            if (themeName != null) setState(() => _themeName = themeName);
          },
        ),
        const SizedBox(height: AppSpacing.xxLarge),
        FilledButton.icon(
          onPressed: _isSaving ? null : () => _saveAppearance(group),
          icon: const Icon(Icons.save),
          label: const Text('Save appearance'),
        ),
      ],
    );
  }

  Widget _buildSubscriptionsTab(Group group) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _addCategories(group),
              icon: const Icon(Icons.add),
              label: const Text('Add categories'),
            ),
          ),
        ),
        Expanded(
          child: group.subscriptions.isEmpty
              ? const Center(
                  child: Text('No categories yet. Add categories from a feed.'),
                )
              : ListView(
                  children: [
                    for (final subscription in group.subscriptions)
                      _subscriptionTile(group, subscription),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _addCategories(Group group) async {
    final publishers = Hive.box<Publisher>(MyBox.publishers).values.toList();
    if (publishers.isEmpty) {
      final shouldOpenSubscriptions = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No feeds yet'),
          content: const Text('Add a feed before choosing its categories.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add a feed'),
            ),
          ],
        ),
      );
      if (shouldOpenSubscriptions == true && mounted) {
        context.push(Routes.subscriptions);
      }
      return;
    }

    final publisher = await showModalBottomSheet<Publisher>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: AppInsets.modalHeader,
              child: Text(
                'Choose a feed',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final publisher in publishers)
              ListTile(
                leading: PublisherIcon(publisher),
                title: Text(publisher.name),
                onTap: () => Navigator.pop(context, publisher),
              ),
          ],
        ),
      ),
    );
    if (publisher == null || !mounted) return;

    context.pushNamed(
      Routes.publisher,
      queryParameters: {'id': publisher.id, 'group': group.name},
    );
  }

  Widget _subscriptionTile(Group group, UserSubscription subscription) {
    final publisher = Hive.box<Publisher>(
      MyBox.publishers,
    ).get(subscription.publisherId);
    return ListTile(
      leading: publisher == null
          ? const Icon(Icons.question_mark)
          : PublisherIcon(publisher),
      title: Text(publisher?.name ?? 'Unknown Publisher'),
      subtitle: Text(subscription.category.keys.join(', ')),
      trailing: IconButton(
        tooltip: 'Unsubscribe',
        onPressed: () => _removeSubscription(group, subscription),
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  Widget _buildWatchesTab(Group group) {
    if (group.watches.isEmpty) {
      return const Center(child: Text('No watches in this group.'));
    }
    return ListView(
      children: [
        for (final watch in group.watches)
          ListTile(
            leading: const Icon(Icons.visibility),
            title: Text(watch.watch.name),
            subtitle: Text(watch.url),
            trailing: IconButton(
              tooltip: 'Unsubscribe',
              onPressed: () => _removeWatch(group, watch),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
      ],
    );
  }

  Widget _buildTrendsTab(Group group, Iterable<Trends> trends) {
    if (trends.isEmpty) {
      return const Center(child: Text('No trends available.'));
    }
    return ListView(
      children: [
        for (final trend in trends)
          CheckboxListTile(
            value: group.trends.contains(trend),
            onChanged: _updatingTrends.contains(trend)
                ? null
                : (selected) {
                    _setTrendSelected(group, trend, selected ?? false);
                  },
            secondary: CachedNetworkImage(
              imageUrl: trend.favicon,
              height: AppSizes.thumbnailIcon,
              width: AppSizes.thumbnailIcon,
            ),
            title: Text(trend.name),
            subtitle: Text(trend.url),
            controlAffinity: ListTileControlAffinity.trailing,
          ),
      ],
    );
  }
}
