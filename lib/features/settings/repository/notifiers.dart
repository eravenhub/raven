import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:raven/features/settings/model/settings.dart';

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() => Settings();

  void selectOption(Settings option) {
    state = option;
  }
}

final settingsNotifier = NotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);