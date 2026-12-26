import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:raven/features/settings/model/settings.dart';
import 'package:raven/features/translation/repository/translator.dart';
import 'package:raven/features/common/repository/dio_logging.dart';

class LibreTranslate extends Translator {
  late final Dio _dio;

  LibreTranslate(String baseUrl, {Dio? dio}) {
    _dio =
        dio ??
        createLoggedDio(
          BaseOptions(
            baseUrl: baseUrl,
            contentType: Headers.jsonContentType,
            validateStatus: (status) {
              return true;
            },
          ),
        );

    if (dio == null) {
      _dio.interceptors.add(
        DioCacheInterceptor(
          options: CacheOptions(
            store: HiveCacheStore(Settings().get("temp-dir")),
            policy: CachePolicy.request,
            maxStale: const Duration(days: 7),
            allowPostMethod: true,
          ),
        ),
      );
    }
  }

  @override
  Future<String?> detect(String text) async {
    var response = await _dio.post(
      "/detect",
      data: {"q": text},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
    return response.data;
  }

  @override
  Future<String?> translate(
    String text,
    String? apiKey,
    String? src,
    String dest, {
    bool? isHtml,
  }) async {
    if (text.isEmpty) {
      return text;
    }

    var response = await _dio.post(
      "/translate",
      data: {
        "q": text,
        "source": src ?? "auto",
        "target": dest,
        "api_key": apiKey,
        "format": isHtml == true ? "html" : "text",
      },
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
    return response.data["translatedText"];
  }

  @override
  Future<List<String>> languages() async {
    var response = await _dio.get("/languages");
    return response.data[0]["targets"].cast<String>();
  }

  @override
  Future<bool> healthy() async {
    var response = await _dio.get("/health");
    return response.statusCode == 200;
  }
}
