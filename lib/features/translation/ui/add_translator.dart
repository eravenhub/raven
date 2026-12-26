import 'package:dio/dio.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/translation/repository/factory.dart';
import 'package:raven/features/translation/repository/translator.dart';

class LibreTranslatePage extends StatefulWidget {
  @override
  State<LibreTranslatePage> createState() => _LibreTranslatePageState();
}

class _LibreTranslatePageState extends State<LibreTranslatePage> {
  final TextEditingController instance = TextEditingController();
  final TextEditingController apiKey = TextEditingController();
  final TextEditingController language = TextEditingController();

  String prefLang = Settings().get(Settings.libreTranslateLang);
  List<String> languages = [];
  bool validInstance = false;
  bool validKey = false;
  bool validLang = false;

  @override
  void initState() {
    super.initState();
    instance.text = Settings().get(Settings.libreTranslateInstance);
    apiKey.text = Settings().get(Settings.libreTranslateKey);
    language.text = Settings().get(Settings.libreTranslateLang);
  }

  bool _hasValidInstanceUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        uri.hasAuthority &&
        uri.host.isNotEmpty &&
        (uri.scheme == "http" || uri.scheme == "https");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("LibreTranslate instance")),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          TextField(
            decoration: InputDecoration(
              label: Text("Instance"),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.small),
              ),
              suffixIcon: Icon(
                validInstance ? Icons.check_circle : null,
                color: validInstance ? Colors.green : null,
              ),
            ),
            onChanged: (value) {
              setState(() {
                validInstance = false;
              });
            },
            controller: instance,
          ),
          const SizedBox(height: AppSpacing.large),
          TextField(
            decoration: InputDecoration(
              label: Text("API Key"),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.small),
              ),
              suffixIcon: Icon(
                validInstance ? Icons.check_circle : null,
                color: validInstance ? Colors.green : null,
              ),
            ),
            onChanged: (value) {
              setState(() {
                validKey = false;
              });
            },
            controller: apiKey,
          ),
          const SizedBox(height: AppSpacing.large),
          Autocomplete<String>(
            fieldViewBuilder: (_, _, focusNode, onFieldSubmitted) {
              language.addListener(() {
                setState(() {
                  prefLang = language.text;
                });
                if (languages.contains(language.text)) {
                  setState(() {
                    validLang = true;
                  });
                } else {
                  setState(() {
                    validLang = false;
                  });
                }
              });
              return TextField(
                enabled: languages.isNotEmpty,
                decoration: InputDecoration(
                  label: Text("Preferred Language"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                  ),
                  suffixIcon: Icon(
                    validLang ? Icons.check_circle : null,
                    color: validLang ? Colors.green : null,
                  ),
                ),
                controller: language,
                focusNode: focusNode,
                onTap: onFieldSubmitted,
              );
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Card(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      child: ListTile(
                        leading: Icon(Icons.language),
                        title: Text(
                          Translator.languageCodes[options.toList()[index]] ??
                              "",
                        ),
                        subtitle: Text(options.toList()[index]),
                      ),
                      onTap: () {
                        onSelected(options.toList()[index]);
                        setState(() {
                          prefLang = options.toList()[index];
                        });
                      },
                    );
                  },
                ),
              );
            },
            optionsBuilder: (TextEditingValue value) {
              if (value.text.isEmpty) {
                return [];
              }
              return languages.where((suggestion) {
                return suggestion.toLowerCase().contains(
                  value.text.toLowerCase(),
                );
              }).toList();
            },
          ),
          const SizedBox(height: AppSpacing.large),
          SwitchListTile(
            title: Text("Automatic"),
            subtitle: Text(
              "Translate automatically when language is other than you prefer",
            ),
            onChanged: (value) {},
            value: true,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: Text(validLang ? "Save" : "Test"),
        icon: Icon(validLang ? Icons.save : Icons.network_ping),
        onPressed: () async {
          final instanceUrl = instance.text.trim();
          if (!_hasValidInstanceUrl(instanceUrl)) {
            setState(() {
              validInstance = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "Enter a valid instance URL, including http:// or https://.",
                ),
              ),
            );
            return;
          }

          var translator = getTranslator(Settings(), instanceUrl: instanceUrl);
          await translator
              .healthy()
              .onError((error, stackTrace) {
                return false;
              })
              .then((value) {
                setState(() {
                  validInstance = value;
                });
              });

          try {
            final availableLanguages = await translator.languages();
            setState(() {
              languages = availableLanguages;
            });
          } on DioException catch (error, stackTrace) {
            AppLogger.error(
              'Failed to load translation languages',
              source: 'translation',
              error: error,
              stackTrace: stackTrace,
            );
            setState(() {
              validInstance = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Failed to load languages: ${error.message ?? error}",
                ),
              ),
            );
            return;
          }
          AppLogger.info(
            'Loaded ${languages.length} translation languages',
            source: 'translation',
          );

          if (prefLang.isNotEmpty) {
            var testResult = await translator.translate(
              "Success",
              apiKey.text,
              "en",
              prefLang,
            );
            String message = testResult ?? "You might need an API key";
            if (testResult != null) {
              setState(() {
                validInstance = true;
                validKey = true;
              });
            } else {
              validKey = false;
            }
            var snackBar = SnackBar(content: Text(message));
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
          }

          if (validLang && validInstance && validKey) {
            Settings().put(Settings.libreTranslateEnabled, true);
            Settings().put(Settings.libreTranslateInstance, instanceUrl);
            Settings().put(Settings.libreTranslateKey, apiKey.text);
            Settings().put(Settings.libreTranslateLang, language.text);
            context.pop(true);
          } else {
            Settings().put(Settings.libreTranslateEnabled, false);
          }
        },
      ),
    );
  }
}
