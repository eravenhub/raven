import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:raven/features/settings/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';

class BlockedWordsPage extends ConsumerStatefulWidget {
  const BlockedWordsPage({super.key});

  @override
  ConsumerState<BlockedWordsPage> createState() => _BlockedWordsPageState();
}

class _BlockedWordsPageState extends ConsumerState<BlockedWordsPage> {
  final TextEditingController _controller = TextEditingController();
  final Set<int> _selectedIndices = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addItem() {
    if (_controller.text.isNotEmpty) {
      ref.read(blockedWordsProvider.notifier).addItem(_controller.text);
      _controller.clear();
      Navigator.of(context).pop();
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Item'),
        content: TextField(
          controller: _controller,
          decoration: const InputDecoration(
            hintText: 'Enter item name',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _addItem(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(onPressed: _addItem, child: const Text('Add')),
        ],
      ),
    );
  }

  void _deleteSelected() {
    if (_selectedIndices.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete BlockedWords'),
        content: Text('Delete ${_selectedIndices.length} selected item(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(blockedWordsProvider.notifier)
                  .deleteMultipleItems(_selectedIndices.toList());
              _selectedIndices.clear();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BlockedWords = ref.watch(blockedWordsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BlockedWords List'),
        actions: [
          if (_selectedIndices.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Center(child: Text('${_selectedIndices.length} selected')),
            ),
        ],
      ),
      body: BlockedWords.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: AppSizes.emptyStateIcon),
                  const SizedBox(height: AppSpacing.large),
                  Text(
                    'No blocked words yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    'Tap the + button to add an item',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: BlockedWords.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedIndices.contains(index);
                return ListTile(
                  selected: isSelected,
                  leading: Checkbox(
                    value: isSelected,
                    onChanged: (_) {
                      setState(() {
                        if (isSelected) {
                          _selectedIndices.remove(index);
                        } else {
                          _selectedIndices.add(index);
                        }
                      });
                    },
                  ),
                  title: Text(BlockedWords[index]),
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedIndices.remove(index);
                      } else {
                        _selectedIndices.add(index);
                      }
                    });
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      ref.read(blockedWordsProvider.notifier).deleteItem(index);
                      _selectedIndices.remove(index);
                    },
                  ),
                );
              },
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_selectedIndices.isNotEmpty)
            FloatingActionButton(
              heroTag: 'delete_btn',
              backgroundColor: Colors.red,
              onPressed: _deleteSelected,
              child: const Icon(Icons.delete),
            ),
          const SizedBox(height: AppSpacing.large),
          FloatingActionButton(
            heroTag: 'add_btn',
            onPressed: _showAddDialog,
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
