import 'package:hive_ce_flutter/adapters.dart';
import 'package:klaws/model/trend/trends.dart';
import 'package:raven/features/settings/model/options.dart';

class Settings {
  static const theme = "theme";
  static const appearanceMode = "appearance_mode";
  static const fontFamily = "font_family";
  static const defaultGroup = "default_group";
  static const selectedGroup = "selected_group";
  static const fontSize = "font_size";
  static const trendProviders = "trends_provider";
  static const searchResultsProvider = "search_results_provider";
  static const searxngInstance = "searxng_instance";
  static const keepSearchHistory = "keep_search_history";
  static const showImages = "show_images";
  static const cacheRequests = "cache_requests";
  static const cacheExpiry = "cache_expiry";
  static const publisherUpdateMode = "publisher_update_mode";
  static const faviconsProvider = "favicons_provider";
  static const bannedWords = "banned_words";
  static const libreTranslateEnabled = "libre_translate_enabled";
  static const libreTranslateInstance = "libre_translate_instance";
  static const libreTranslateKey = "libre_translate_key";
  static const libreTranslateLang = "libre_translate_language";

  var box = Hive.box('settings');

  void init() {
    var options = defaultOptions();
    for (var option in options.entries) {
      box.put(option.key, option.value);
    }
    box.put("init", true);
  }

  void put(String key, dynamic value) {
    box.put(key, value);
  }

  dynamic get(String key) {
    var value = box.get(key, defaultValue: defaultOptions()[key]);
    if (value is Enum) {
      return value.name;
    }
    if (value is List) {
      switch (key) {
        case "trends_provider":
          return (value.cast<Trends>());
      }
    }
    return value;
  }

  Map<String, Type> options() {
    return {
      theme: String,
      appearanceMode: AppearanceMode,
      fontFamily: AppFont,
      fontSize: FontSize,
      trendProviders: List<Trends>,
      searchResultsProvider: SearchResultsProvider,
      searxngInstance: String,
      keepSearchHistory: bool,
      showImages: bool,
      cacheRequests: bool,
      cacheExpiry: CacheExpiry,
      publisherUpdateMode: PublisherUpdateMode,
      faviconsProvider: FaviconProvider,
      bannedWords: List<String>,
      libreTranslateEnabled: bool,
      libreTranslateInstance: String,
      libreTranslateKey: String,
      libreTranslateLang: String,
    };
  }

  Map defaultOptions() {
    return {
      theme: "Material You",
      appearanceMode: AppearanceMode.system,
      fontFamily: AppFont.system,
      fontSize: FontSize.normal,
      trendProviders: [],
      searchResultsProvider: SearchResultsProvider.duckduckgo,
      searxngInstance: "",
      keepSearchHistory: true,
      showImages: true,
      cacheRequests: true,
      cacheExpiry: CacheExpiry.m5,
      publisherUpdateMode: PublisherUpdateMode.onLaunch,
      faviconsProvider: FaviconProvider.faviconis,
      bannedWords: [],
      libreTranslateEnabled: false,
      libreTranslateInstance: "",
      libreTranslateKey: "",
      libreTranslateLang: "",
    };
  }
}
