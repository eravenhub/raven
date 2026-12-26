import 'package:material_ui/material_ui.dart';

Future<String?> showSelectionDialog(
  BuildContext context,
  String title,
  List<String> options,
) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      final dialogBackgroundColor =
          Theme.of(context).dialogTheme.backgroundColor ??
          Theme.of(context).colorScheme.surfaceContainerHigh;
      return AlertDialog(
        backgroundColor: dialogBackgroundColor,
        title: Text(title),
        content: SingleChildScrollView(
          child: ListBody(
            children: options.map((String option) {
              return ListTile(
                title: Text(option),
                tileColor: dialogBackgroundColor,
                onTap: () {
                  Navigator.of(context).pop(option);
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancel'),
          ),
        ],
      );
    },
  );
}
