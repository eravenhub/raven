import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/hive/boxes.dart';

class LogsPage extends StatelessWidget {
  const LogsPage({super.key, this.sourceFilter});

  final String? sourceFilter;

  @override
  Widget build(BuildContext context) {
    final logsBox = Hive.box<String>(MyBox.logs);
    final isNetworkLogs = sourceFilter == 'network';

    return Scaffold(
      appBar: AppBar(
        title: Text(isNetworkLogs ? 'Network logs' : 'App logs'),
        actions: [
          IconButton(
            tooltip: isNetworkLogs ? 'Clear network logs' : 'Clear app logs',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _clearLogs(context),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<String>>(
        valueListenable: logsBox.listenable(),
        builder: (context, box, _) {
          final entries =
              box.values
                  .map(AppLogEntry.fromJson)
                  .where(
                    (entry) =>
                        sourceFilter == null || entry.source == sourceFilter,
                  )
                  .toList()
                ..sort(
                  (left, right) => right.timestamp.compareTo(left.timestamp),
                );

          if (entries.isEmpty) {
            return const Center(child: Text('No logs yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.medium),
            itemCount: entries.length,
            itemBuilder: (context, index) =>
                _LogEntryTile(entry: entries[index]),
          );
        },
      ),
    );
  }

  Future<void> _clearLogs(BuildContext context) async {
    final isNetworkLogs = sourceFilter == 'network';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isNetworkLogs ? 'Clear network logs?' : 'Clear app logs?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await AppLogger.clear(source: sourceFilter);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Logs cleared')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not clear logs: $error')));
      }
    }
  }
}

class _LogEntryTile extends StatelessWidget {
  const _LogEntryTile({required this.entry});

  final AppLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = switch (entry.level) {
      AppLogLevel.debug => colorScheme.onSurfaceVariant,
      AppLogLevel.info => colorScheme.primary,
      AppLogLevel.warning => colorScheme.tertiary,
      AppLogLevel.error => colorScheme.error,
    };
    final details = [
      if (entry.error != null) entry.error!,
      if (entry.stackTrace != null) entry.stackTrace!,
    ].join('\n\n');

    return Card(
      child: ListTile(
        leading: Icon(Icons.circle, size: AppSizes.smallIcon, color: color),
        title: Text(entry.message),
        subtitle: Text(
          '${entry.timestamp.toLocal()}  •  ${entry.level.name.toUpperCase()}  •  ${entry.source}',
        ),
        isThreeLine: true,
        onTap: details.isEmpty
            ? null
            : () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(entry.message),
                  content: SingleChildScrollView(
                    child: SelectableText(details),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
