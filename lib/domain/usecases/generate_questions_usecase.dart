// ========== generate_questions_usecase.dart ==========
import '../../core/errors/app_exception.dart';
import '../../data/models/ai_response_model.dart';
import '../interfaces/ai_repository_interface.dart';

/// Use case pour générer des questions à partir d'un fichier
class GenerateQuestionsUseCase {
  final AiRepositoryInterface repository;

  GenerateQuestionsUseCase({required this.repository});

  /// Génère des questions basées sur le contenu
  Future<AiResponseModel> execute(
    String content,
    String model, {
    int questionCount = 5,
  }) async {
    if (content.trim().isEmpty) {
      throw AppException('Le contenu est vide');
    }

    if (questionCount <= 0 || questionCount > 20) {
      throw AppException('Le nombre de questions doit être entre 1 et 20');
    }

    try {
      return await repository.generateQuestions(
        content,
        model,
        questionCount: questionCount,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de la génération: ${e.toString()}');
    }
  }
}
