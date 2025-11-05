// ========== get_recent_files_usecase.dart ==========

import '../../core/errors/app_exception.dart';
import '../../data/models/file_model.dart';
import '../interfaces/file_repository_interface.dart';

/// Use case pour récupérer les fichiers récents
class GetRecentFilesUseCase {
  final FileRepositoryInterface repository;

  GetRecentFilesUseCase({required this.repository});

  /// Récupère la liste des fichiers récents
  Future<List<FileModel>> execute() async {
    try {
      return await repository.getRecentFiles();
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de la récupération: ${e.toString()}');
    }
  }
}
