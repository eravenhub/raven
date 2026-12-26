import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/groups/repository/groups_provider.dart';
import 'package:raven/features/subscriptions/model/selected_category.dart';
import 'package:raven/features/subscriptions/repository/subscriptions_interactions.dart';

class CategoryPage extends ConsumerWidget {
  final Publisher publisher;
  final String? groupName;

  const CategoryPage({required this.publisher, this.groupName, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupsNotifierProvider);
    final targetGroup = groupName == null
        ? null
        : groups.where((group) => group.name == groupName).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          groupName == null
              ? '${publisher.name} categories'
              : 'Add categories to $groupName',
        ),
      ),
      body: ref
          .watch(categoryProvider(publisher))
          .when(
            data: (categories) {
              final availableCategories = categories.isEmpty
                  ? {'': ''}
                  : categories;
              if (groupName != null && targetGroup == null) {
                return const Center(
                  child: Text('This group no longer exists.'),
                );
              }
              return ListView(
                children: availableCategories.entries.map((category) {
                  final subscription = UserSubscription(
                    publisherId: publisher.id,
                    category: {category.key: category.value},
                  );
                  final assignedGroups = groups
                      .where(
                        (group) =>
                            _hasSubscription(group.subscriptions, subscription),
                      )
                      .toList();

                  if (targetGroup != null) {
                    return CheckboxListTile(
                      title: Text(category.key),
                      subtitle: _categorySubtitle(category.value),
                      value: _hasSubscription(
                        targetGroup.subscriptions,
                        subscription,
                      ),
                      onChanged: (selected) {
                        if (selected == null) return;
                        addUserSubscription(publisher, category);
                        _setGroupAssignment(
                          context,
                          ref,
                          targetGroup.name,
                          subscription,
                          selected,
                        );
                      },
                    );
                  }

                  return ListTile(
                    title: Text(category.key),
                    subtitle: Text(
                      [
                        if (category.value.isNotEmpty) category.value,
                        assignedGroups.isEmpty
                            ? 'Not in a group'
                            : 'In ${assignedGroups.length} '
                                  'group${assignedGroups.length == 1 ? '' : 's'}',
                      ].join('\n'),
                    ),
                    isThreeLine: category.value.isNotEmpty,
                    trailing: const Icon(Icons.create_new_folder_outlined),
                    onTap: () =>
                        _openGroupPicker(context, ref, category, subscription),
                  );
                }).toList(),
              );
            },
            error: (error, stackTrace) =>
                Center(child: Text('Could not load categories: $error')),
            loading: () => const Center(child: LinearProgressIndicator()),
          ),
    );
  }

  Widget? _categorySubtitle(String value) {
    return value.isEmpty ? null : Text(value);
  }

  Future<void> _openGroupPicker(
    BuildContext context,
    WidgetRef ref,
    MapEntry<String, String> category,
    UserSubscription subscription,
  ) async {
    addUserSubscription(publisher, category);
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Consumer(
          builder: (context, sheetRef, child) {
            final groups = sheetRef.watch(groupsNotifierProvider);
            if (groups.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.xxLarge),
                child: Text('Create a group to organize this category.'),
              );
            }
            return ListView(
              shrinkWrap: true,
              children: [
                const Padding(
                  padding: AppInsets.modalHeader,
                  child: Text('Choose groups'),
                ),
                for (final group in groups)
                  CheckboxListTile(
                    title: Text(group.name),
                    value: _hasSubscription(group.subscriptions, subscription),
                    onChanged: (selected) {
                      if (selected == null) return;
                      _setGroupAssignment(
                        context,
                        sheetRef,
                        group.name,
                        subscription,
                        selected,
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _setGroupAssignment(
    BuildContext context,
    WidgetRef ref,
    String groupName,
    UserSubscription subscription,
    bool selected,
  ) async {
    try {
      final notifier = ref.read(groupsNotifierProvider.notifier);
      if (selected) {
        await notifier.addSubscription(groupName, subscription);
      } else {
        await notifier.removeSubscription(groupName, subscription);
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update group: $error')),
        );
      }
    }
  }
}

bool _hasSubscription(
  Set<UserSubscription> subscriptions,
  UserSubscription target,
) {
  return subscriptions.any((subscription) {
    if (subscription.publisherId != target.publisherId ||
        subscription.category.length != target.category.length) {
      return false;
    }
    return subscription.category.entries.every(
      (entry) => target.category[entry.key] == entry.value,
    );
  });
}
