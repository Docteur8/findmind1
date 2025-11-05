// ========== analyze_sentiment_usecase.dart ==========

import '../../core/errors/app_exception.dart';
import '../../data/models/ai_response_model.dart';
import '../interfaces/ai_repository_interface.dart';

/// Use case pour analyser le sentiment d'un fichier
class AnalyzeSentimentUseCase {
  final AiRepositoryInterface repository;

  AnalyzeSentimentUseCase({required this.repository});

  /// Analyse le sentiment du contenu
  Future<AiResponseModel> execute(String content, String model) async {
    if (content.trim().isEmpty) {
      throw AppException('Le contenu à analyser est vide');
    }

    try {
      return await repository.analyzeSentiment(content, model);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de l\'analyse: ${e.toString()}');
    }
  }
}
