//lib/domain/usecases/export_file_usecase.dart
import '../interfaces/file_repository_interface.dart';

class ExportFileUseCase {
  final FileRepositoryInterface repository;
  
  ExportFileUseCase({required this.repository});
  
  Future<void> execute(String content, String fileName) async {
    return repository.exportFile(content, fileName);
  }
}