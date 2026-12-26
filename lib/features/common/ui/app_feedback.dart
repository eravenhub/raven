import 'package:material_ui/material_ui.dart';

final appScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void showAppSnackBar(SnackBar snackBar) {
  appScaffoldMessengerKey.currentState?.showSnackBar(snackBar);
}
