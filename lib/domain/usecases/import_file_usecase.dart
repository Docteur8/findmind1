// ========== import_file_usecase.dart ==========

import '../../core/errors/app_exception.dart';
import '../interfaces/file_repository_interface.dart';
import '../../data/models/file_model.dart';

/// Use case pour importer un fichier
class ImportFileUseCase {
  final FileRepositoryInterface repository;

  ImportFileUseCase({required this.repository});

  /// Importe un fichier depuis le système
  Future<FileModel> execute() async {
    try {
      return await repository.importFile();
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de l\'importation: ${e.toString()}');
    }
  }
}
