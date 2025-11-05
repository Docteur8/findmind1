//lib/data/repositories/ai_repository.dart
import '../../domain/interfaces/ai_repository_interface.dart';
import '../datasources/ai_api_datasource.dart';
import '../models/ai_response_model.dart';

/// Repository pour les opérations IA
class AiRepository implements AiRepositoryInterface {
  final AiApiDataSource dataSource;

  AiRepository({required this.dataSource});

  @override
  Future<AiResponseModel> sendMessage({
    required String message,
    required String model,
    List<Map<String, String>>? conversationHistory,
  }) async {
    return dataSource.sendMessage(
      message: message,
      model: model,
      conversationHistory: conversationHistory,
    );
  }

  @override
  Future<AiResponseModel> summarizeContent(
    String content,
    String model, {
    int? maxLength,
    String language = 'français',
  }) async {
    return dataSource.summarizeContent(
      content,
      model,
      maxLength: maxLength,
      language: language,
    );
  }

  @override
  Future<AiResponseModel> summarizeContentStructured(
    String content,
    String model, {
    bool includeKeyPoints = true,
    bool includeStatistics = false,
  }) async {
    return dataSource.summarizeContentStructured(
      content,
      model,
      includeKeyPoints: includeKeyPoints,
      includeStatistics: includeStatistics,
    );
  }

  @override
  Future<AiResponseModel> organizeContent(
    String content,
    String model, {
    String? organizationType,
  }) async {
    return dataSource.organizeContent(
      content,
      model,
      organizationType: organizationType,
    );
  }

  @override
  Future<AiResponseModel> extractKeyInformation(
    String content,
    String model, {
    List<String>? specificFields,
  }) async {
    return dataSource.extractKeyInformation(
      content,
      model,
      specificFields: specificFields,
    );
  }

  @override
  Future<AiResponseModel> translateContent(
    String content,
    String model, {
    required String targetLanguage,
    String sourceLanguage = 'auto',
  }) async {
    return dataSource.translateContent(
      content,
      model,
      targetLanguage: targetLanguage,
      sourceLanguage: sourceLanguage,
    );
  }

  @override
  Future<AiResponseModel> analyzeSentiment(String content, String model) async {
    return dataSource.analyzeSentiment(content, model);
  }

  @override
  Future<AiResponseModel> generateQuestions(
    String content,
    String model, {
    int questionCount = 5,
  }) async {
    return dataSource.generateQuestions(
      content,
      model,
      questionCount: questionCount,
    );
  }
}
