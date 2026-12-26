
//
// Future<AppResponse> downloadFile(Dio dio, String url, String info) async {
//   try {
//     String savePath = await localPath;
//     getStoragePermission();
//     await dio.download(url, savePath, onReceiveProgress: (received, total) {
//       if (total != -1) {
//         // print("Download progress: ${(received / total * 100).toStringAsFixed(0)}%");
//       }
//     });
//     return AppResponse(
//       success: true,
//       message: "Download successful: $url",
//       info: info,
//       object: savePath,
//     );
//   } catch (e) {
//     return AppResponse(
//       success: false,
//       message: "Download failed: $url",
//       info: info,
//       object: e,
//     );
//   }
// }
//
//
