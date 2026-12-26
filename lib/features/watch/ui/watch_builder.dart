import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:klaws/klaws.dart';
import 'package:klaws/model/watch/watch.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/providers.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/watch/model/user_watch.dart';
import 'package:raven/hive/boxes.dart';

class WatchBuilder extends ConsumerStatefulWidget {
  final Watch watch;
  final String watchKey;

  const WatchBuilder({required this.watch, required this.watchKey, super.key});

  @override
  ConsumerState<WatchBuilder> createState() => _WatchBuilderState();
}

class _WatchBuilderState extends ConsumerState<WatchBuilder> {
  final Map<String, String> _replacements = {};
  final Map<String, Future<List<String>>> _optionSuggestions = {};
  IconData _fabIcon = Icons.save;
  bool _isChecking = false;

  Future<List<String>> _getOptionSuggestions(String optionName) {
    return _optionSuggestions.putIfAbsent(optionName, () async {
      try {
        return await getWatchOptionSuggestions(
              widget.watch,
              optionName,
              ref.read(dioProvider),
            ) ??
            const [];
      } catch (error, stackTrace) {
        AppLogger.error(
          'Failed to load suggestions for watch option "$optionName"',
          source: 'watch',
          error: error,
          stackTrace: stackTrace,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not load watch suggestions.')),
          );
        }
        return const [];
      }
    });
  }

  void _onInputChanged(String name, String value) {
    setState(() {
      _replacements[name] = value;
      _fabIcon = Icons.save;
    });
  }

  Future<void> _checkAndSave() async {
    setState(() {
      _isChecking = true;
    });
    try {
      await _performCheckAndSave();
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _performCheckAndSave() async {
    final finalUrl = _replaceOptions(widget.watch.url);
    final followUrl = _replaceOptions(widget.watch.items?.url ?? "");
    Items? items;
    try {
      items = await extractWatchContent(
        widget.watch,
        finalUrl,
        ref.read(dioProvider),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _fabIcon = Icons.error_outline;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to add watch")));
      return;
    }

    if (!mounted) return;
    if (items == null) {
      setState(() {
        _fabIcon = Icons.error_outline;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This watch did not return any content.")),
      );
      return;
    }

    final key = widget.watchKey + finalUrl;
    final userWatches = Hive.box<UserWatch>(MyBox.userWatches);
    if (userWatches.containsKey(key) ||
        userWatches.values.any(
          (userWatch) =>
              userWatch.sourceWatchKey.isEmpty &&
              userWatch.watch.url == widget.watch.url &&
              userWatch.url == finalUrl,
        )) {
      setState(() {
        _fabIcon = Icons.check;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This watch is already added.")),
      );
      return;
    }

    widget.watch.items?.url = followUrl;
    try {
      await userWatches.put(
        key,
        UserWatch(
          watch: widget.watch,
          lastChecked: DateTime.now(),
          url: finalUrl,
          sourceWatchKey: widget.watchKey,
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _fabIcon = Icons.error_outline;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Watch works, but could not be saved: $error"),
          ),
        );
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      _fabIcon = Icons.check;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Watch checked and added.")));
  }

  String _replaceOptions(String template) {
    var result = template;
    for (final replacement in _replacements.entries) {
      result = result.replaceAll("{${replacement.key}}", replacement.value);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Build watch")),
      body: ListView(
        children: widget.watch.options.map((option) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.small),
            child: Autocomplete<String>(
              optionsBuilder: (value) async {
                if (value.text.isEmpty) return const [];
                final suggestions = await _getOptionSuggestions(option.name);
                return suggestions.where(
                  (suggestion) => suggestion.toLowerCase().contains(
                    value.text.toLowerCase(),
                  ),
                );
              },
              fieldViewBuilder:
                  (context, controller, focusNode, onFieldSubmitted) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        label: Text("${option.description} // ${option.name}"),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.small),
                        ),
                        hintText: "example: ${option.example}",
                      ),
                      enabled: !_isChecking,
                      onChanged: (value) {
                        _onInputChanged(option.name, value);
                      },
                      onSubmitted: (_) => onFieldSubmitted(),
                    );
                  },
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: Theme.of(context).cardTheme.elevation ?? 0,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final suggestion = options.elementAt(index);
                        return ListTile(
                          title: Text(suggestion),
                          onTap: () => onSelected(suggestion),
                        );
                      },
                    ),
                  ),
                );
              },
              onSelected: (value) {
                _onInputChanged(option.name, value);
              },
            ),
          );
        }).toList(),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _isChecking ? null : _checkAndSave,
        child: _isChecking ? const CircularProgressIndicator() : Icon(_fabIcon),
      ),
    );
  }
}
