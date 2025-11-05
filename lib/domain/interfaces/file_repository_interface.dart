//lib/domain/interfaces/file_repository_interface.dart
import '../../data/models/file_model.dart';

abstract class FileRepositoryInterface {
  Future<FileModel> importFile();
  Future<void> exportFile(String content, String fileName);
  Future<List<FileModel>> getRecentFiles();
}
