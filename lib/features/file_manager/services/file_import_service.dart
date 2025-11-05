//lib/features/file_manager/services/file_import_service.dart
import '../../../data/models/file_model.dart';
import '../../../data/repositories/file_repository.dart';

class FileImportService {
  final FileRepository fileRepository;

  FileImportService({required this.fileRepository});

  Future<FileModel?> importFile() async {
    try {
      return await fileRepository.importFile();
    } catch (e) {
      rethrow;
    }
  }
}
