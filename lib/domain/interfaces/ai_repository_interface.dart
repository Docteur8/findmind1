//lib/domain/interfaces/ai_repository_interface.dart
import '../../data/models/ai_response_model.dart';

/// Interface du repository pour l'IA
abstract class AiRepositoryInterface {
  /// Envoie un message à l'IA
  Future<AiResponseModel> sendMessage({
    required String message,
    required String model,
    List<Map<String, String>>? conversationHistory,
  });
  
  /// Résume un contenu
  Future<AiResponseModel> summarizeContent(
    String content, 
    String model, {
    int? maxLength,
    String language = 'français',
  });
  
  /// Résume un contenu avec format structuré
  Future<AiResponseModel> summarizeContentStructured(
    String content,
    String model, {
    bool includeKeyPoints = true,
    bool includeStatistics = false,
  });
  
  /// Réorganise un contenu
  Future<AiResponseModel> organizeContent(
    String content, 
    String model, {
    String? organizationType,
  });
  
  /// Extrait des informations clés d'un contenu
  Future<AiResponseModel> extractKeyInformation(
    String content,
    String model, {
    List<String>? specificFields,
  });
  
  /// Traduit un contenu
  Future<AiResponseModel> translateContent(
    String content,
    String model, {
    required String targetLanguage,
    String sourceLanguage = 'auto',
  });
  
  /// Analyse le sentiment d'un contenu
  Future<AiResponseModel> analyzeSentiment(
    String content,
    String model,
  );
  
  /// Génère des questions à partir d'un contenu
  Future<AiResponseModel> generateQuestions(
    String content,
    String model, {
    int questionCount = 5,
  });
}