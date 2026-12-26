import 'package:klaws/repository/zip.dart';

class SavedRepo {
  final String url;
  final DateTime lastUpdateCheck;
  final RepoMetadata repo;

  SavedRepo.name({
    required this.url,
    required this.lastUpdateCheck,
    required this.repo,
  });
}
