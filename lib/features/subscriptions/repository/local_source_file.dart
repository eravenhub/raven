import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> persistSourceFile({
  required String fileName,
  required List<int> bytes,
}) async {
  final directory = await getApplicationSupportDirectory();
  final sourcesDirectory = Directory(p.join(directory.path, 'source_files'));
  await sourcesDirectory.create(recursive: true);

  final extension = p.extension(fileName);
  final name = md5.convert(bytes).toString() + extension;
  final file = File(p.join(sourcesDirectory.path, name));
  await file.writeAsBytes(bytes, flush: true);
  return file.uri.toString();
}
