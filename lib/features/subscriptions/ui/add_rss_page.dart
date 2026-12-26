import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:klaws/klaws.dart';
import 'package:klaws/model/publisher/publisher.dart';
import 'package:raven/features/common/repository/app_logger.dart';
import 'package:raven/features/common/repository/dio_logging.dart';
import 'package:raven/features/common/repository/favicon_provider.dart';
import 'package:raven/features/common/ui/design_tokens.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/subscriptions/model/rss_publisher.dart';
import 'package:raven/hive/boxes.dart';
import 'package:rss_dart/dart_rss.dart';

class AddRssPage extends StatefulWidget {
  @override
  State<AddRssPage> createState() => _AddRssPageState();
}

class _AddRssPageState extends State<AddRssPage> {
  final TextEditingController url = TextEditingController();
  final TextEditingController name = TextEditingController();

  String prefLang = Settings().get(Settings.libreTranslateLang);
  List<String> languages = [];
  bool validUrl = false;
  bool validName = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add RSS Feed")),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          TextField(
            decoration: InputDecoration(
              label: Text("URL"),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.small),
              ),
              suffixIcon: Icon(
                validUrl ? Icons.check_circle : null,
                color: validUrl ? Colors.green : null,
              ),
            ),
            onChanged: (value) {
              setState(() {
                validUrl = false;
              });
            },
            controller: url,
          ),
          const SizedBox(height: AppSpacing.large),
          TextField(
            decoration: InputDecoration(
              label: Text("Name"),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.small),
              ),
              suffixIcon: Icon(
                validName ? Icons.check_circle : null,
                color: validName ? Colors.green : null,
              ),
            ),
            onChanged: (value) {
              setState(() {
                validName = false;
              });
            },
            controller: name,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: Text(validUrl ? "Save" : "Test"),
        icon: Icon(validUrl ? Icons.save : Icons.network_ping),
        onPressed: () async {
          try {
            var webFeed = await WebFeed.fromUrl(url.text);
            name.text = webFeed.title;
            var publisher = RssPublisher(
              id: "RSS#${url.text.replaceAll("[^0-9A-Za-z]", "")}",
              name: webFeed.title,
              homePage: url.text,
              hasSearchSupport: false,
              hasCustomSupport: false,
              iconUrl: faviconUrl(url.text),
              siteCategories: [],
            );
            var articles = await extractCategoryArticles(
              publisher,
              name.text,
              1,
              createLoggedDio(),
            );
            if (articles.isNotEmpty) {
              setState(() {
                validUrl = true;
              });
            }
            if (name.text.isNotEmpty) {
              setState(() {
                validName = true;
              });
            }
            if (validUrl && validName) {
              await Hive.box<Publisher>(
                MyBox.publishers,
              ).put(publisher.id, publisher);
              await Hive.box<String>(
                MyBox.publisherSources,
              ).put(publisher.id, url.text);
              context.pop(true);
            }
          } catch (e, stackTrace) {
            AppLogger.warning(
              'Failed to add RSS source',
              source: 'subscriptions',
              error: e,
              stackTrace: stackTrace,
            );
            setState(() {
              validUrl = false;
              validName = false;
            });
          }
        },
      ),
    );
  }
}
