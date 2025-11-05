// ========== translate_content_usecase.dart ==========
import '../../core/errors/app_exception.dart';
import '../../data/models/ai_response_model.dart';
import '../interfaces/ai_repository_interface.dart';

/// Use case pour traduire le contenu d'un fichier
class TranslateContentUseCase {
  final AiRepositoryInterface repository;

  TranslateContentUseCase({required this.repository});

  /// Traduit le contenu dans une langue cible
  Future<AiResponseModel> execute(
    String content,
    String model, {
    required String targetLanguage,
    String sourceLanguage = 'auto',
  }) async {
    if (content.trim().isEmpty) {
      throw AppException('Le contenu à traduire est vide');
    }

    if (targetLanguage.isEmpty) {
      throw AppException('La langue cible n\'est pas spécifiée');
    }

    try {
      return await repository.translateContent(
        content,
        model,
        targetLanguage: targetLanguage,
        sourceLanguage: sourceLanguage,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de la traduction: ${e.toString()}');
    }
  }
}
