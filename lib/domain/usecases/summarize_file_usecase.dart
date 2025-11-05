//lib/domain/usecases/summarize_file_usecase.dart
import '../interfaces/ai_repository_interface.dart';
import '../../data/models/ai_response_model.dart';
import '../../core/errors/app_exception.dart';

/// Use case pour résumer le contenu d'un fichier
class SummarizeFileUseCase {
  final AiRepositoryInterface repository;

  SummarizeFileUseCase({required this.repository});

  /// Exécute le résumé d'un fichier
  ///
  /// [content] Le contenu à résumer
  /// [model] Le modèle IA à utiliser
  /// [maxLength] Longueur maximale du résumé en mots (optionnel)
  /// [language] Langue du résumé (par défaut 'français')
  Future<AiResponseModel> execute(
    String content,
    String model, {
    int? maxLength,
    String language = 'français, english, espagnol',
  }) async {
    // Validation du contenu
    if (content.trim().isEmpty) {
      throw AppException('Le contenu à résumer est vide');
    }

    // Vérification de la longueur minimale
    if (content.split(' ').length < 10) {
      throw AppException('Le contenu est trop court pour être résumé');
    }

    try {
      return await repository.summarizeContent(
        content,
        model,
        maxLength: maxLength,
        language: language,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors du résumé: ${e.toString()}');
    }
  }

  /// Résume un fichier avec un format structuré
  Future<AiResponseModel> executeStructured(
    String content,
    String model, {
    bool includeKeyPoints = true,
    bool includeStatistics = false,
  }) async {
    if (content.trim().isEmpty) {
      throw AppException('Le contenu à résumer est vide');
    }

    try {
      return await repository.summarizeContentStructured(
        content,
        model,
        includeKeyPoints: includeKeyPoints,
        includeStatistics: includeStatistics,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors du résumé structuré: ${e.toString()}');
    }
  }
}
