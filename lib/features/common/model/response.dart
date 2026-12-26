class AppResponse {
  final bool success;
  final String message;
  final String info;
  final Object? object;

  AppResponse({
    required this.success,
    required this.message,
    required this.info,
    required this.object,
  });
}
