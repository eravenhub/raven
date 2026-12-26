import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven/features/groups/model/group.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/groups/ui/group_icons.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/routing/routes.dart';
import 'package:raven/features/settings/repository/notifiers.dart';

class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  Future<void> _createGroup(BuildContext context, WidgetRef ref) async {
    final group = await showDialog<Group>(
      context: context,
      builder: (_) => const GroupFormDialog(),
    );
    if (group == null || !context.mounted) return;

    final groupAlreadyExists = ref
        .read(groupsNotifierProvider)
        .any((savedGroup) => savedGroup.name == group.name);
    if (groupAlreadyExists) {
      _showError(context, 'A group named "${group.name}" already exists.');
      return;
    }

    try {
      await ref.read(groupsNotifierProvider.notifier).saveGroup(group);
    } catch (error) {
      if (context.mounted) {
        _showError(context, 'Could not create group: $error');
      }
    }
  }

  Future<void> _deleteGroup(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete group?'),
        content: Text('Delete "${group.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) return;

    try {
      await ref.read(groupsNotifierProvider.notifier).deleteGroup(group.name);
    } catch (error) {
      if (context.mounted) {
        _showError(context, 'Could not delete group: $error');
      }
    }
  }

  Future<void> _makeDefault(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    try {
      await ref.read(groupsNotifierProvider.notifier).setDefaultGroup(group);
      ref.invalidate(settingsNotifier);
    } catch (error) {
      if (context.mounted) {
        _showError(context, 'Could not set default group: $error');
      }
    }
  }

  Future<void> _loadGroup(
    BuildContext context,
    WidgetRef ref,
    Group group,
  ) async {
    try {
      await ref.read(groupsNotifierProvider.notifier).loadGroup(group);
      if (context.mounted) context.go(Routes.home);
    } catch (error) {
      if (context.mounted) {
        _showError(context, 'Could not load group: $error');
      }
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupsNotifierProvider);
    final defaultGroupName = ref.watch(defaultGroupNameProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Groups')),
      body: groups.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxLarge),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.folder_open,
                      size: AppSizes.emptyStateIcon,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: AppSpacing.large),
                    Text(
                      'No groups yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    const Text(
                      'Create a group to organize your subscriptions.',
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final group = groups[index];
                final isDefault = group.name == defaultGroupName;
                return ListTile(
                  leading: Icon(groupIcons[group.iconId] ?? Icons.category),
                  title: Text(group.name),
                  onTap: () => _loadGroup(context, ref, group),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit group',
                        onPressed: () => context.pushNamed(
                          Routes.groupDetails,
                          pathParameters: {'name': group.name},
                        ),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: isDefault ? 'Default group' : 'Make default',
                        onPressed: isDefault
                            ? null
                            : () => _makeDefault(context, ref, group),
                        icon: Icon(
                          isDefault ? Icons.home : Icons.home_outlined,
                          color: isDefault
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete group',
                        onPressed: () => _deleteGroup(context, ref, group),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createGroup(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New group'),
      ),
    );
  }
}

class GroupFormDialog extends StatefulWidget {
  const GroupFormDialog({super.key});

  @override
  State<GroupFormDialog> createState() => _GroupFormDialogState();
}

class _GroupFormDialogState extends State<GroupFormDialog> {
  late final TextEditingController _nameController;
  late String _iconId;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _iconId = groupIcons.keys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Enter a group name.');
      return;
    }
    Navigator.of(context).pop(
      Group(
        iconId: _iconId,
        name: name,
        subscriptions: {},
        watches: {},
        trends: {},
        themeName: null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create group'),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.8,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Name',
                  errorText: _nameError,
                ),
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: AppSpacing.xLarge),
              Text(
                'Choose an icon',
                style: Theme.of(context).textTheme.titleMedium,
              ),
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
                            borderRadius: BorderRadius.circular(
                              AppRadii.medium,
                            ),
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
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
