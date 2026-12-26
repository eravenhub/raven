import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/translation/repository/libretranslate.dart';
import 'package:raven/features/translation/repository/translator.dart';

Translator getTranslator(Settings settings, {String? instanceUrl}) {
  return LibreTranslate(
    instanceUrl ?? settings.get(Settings.libreTranslateInstance),
  );
}
