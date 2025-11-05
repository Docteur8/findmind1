//lib/features/chat_ai/providers/ai_actions_provider.dart
import 'package:flutter/material.dart';
import '../../../data/models/file_model.dart';
import '../../../data/models/ai_response_model.dart';
import '../../../domain/usecases/summarize_file_usecase.dart';
import '../../../domain/usecases/organize_content_usecase.dart';
import '../../../domain/usecases/extract_key_information_usecase.dart';
import '../../../domain/usecases/analyze_sentiment_usecase.dart';
import '../../../domain/usecases/generate_questions_usecase.dart';
import '../../../domain/usecases/translate_content_usecase.dart';
import '../../../core/constants/app_constants.dart';

/// Provider qui centralise toutes les actions IA
/// Utilise TOUS les use cases définis dans l'application
class AiActionsProvider with ChangeNotifier {
  // Injection de TOUS les use cases
  final SummarizeFileUseCase summarizeFileUseCase;
  final OrganizeContentUseCase organizeContentUseCase;
  final ExtractKeyInformationUseCase extractKeyInformationUseCase;
  final AnalyzeSentimentUseCase analyzeSentimentUseCase;
  final GenerateQuestionsUseCase generateQuestionsUseCase;
  final TranslateContentUseCase translateContentUseCase;

  AiActionsProvider({
    required this.summarizeFileUseCase,
    required this.organizeContentUseCase,
    required this.extractKeyInformationUseCase,
    required this.analyzeSentimentUseCase,
    required this.generateQuestionsUseCase,
    required this.translateContentUseCase,
  });

  // État
  bool _isLoading = false;
  String? _errorMessage;
  AiResponseModel? _lastResponse;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AiResponseModel? get lastResponse => _lastResponse;

  // ========== RÉSUMÉ ==========

  /// Résumé simple avec longueur optionnelle
  Future<void> summarize(
    FileModel file, {
    int? maxLength,
    String language = 'français',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _lastResponse = await summarizeFileUseCase.execute(
        file.content,
        AppConstants.defaultAiModel,
        maxLength: maxLength,
        language: language,
      );
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors du résumé: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Résumé structuré avec points clés
  Future<void> summarizeStructured(
    FileModel file, {
    bool includeKeyPoints = true,
    bool includeStatistics = false,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _lastResponse = await summarizeFileUseCase.executeStructured(
        file.content,
        AppConstants.defaultAiModel,
        includeKeyPoints: includeKeyPoints,
        includeStatistics: includeStatistics,
      );
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors du résumé structuré: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ========== ORGANISATION ==========

  /// Réorganise le contenu selon un type spécifique
  Future<void> organize(
    FileModel file, {
    OrganizationType? type,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (type != null) {
        _lastResponse = await organizeContentUseCase.executeWithType(
          file.content,
          AppConstants.defaultAiModel,
          type,
        );
      } else {
        _lastResponse = await organizeContentUseCase.execute(
          file.content,
          AppConstants.defaultAiModel,
        );
      }
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors de la réorganisation: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Organise par chronologie
  Future<void> organizeChronologically(FileModel file) async {
    return organize(file, type: OrganizationType.chronological);
  }

  /// Organise par thème
  Future<void> organizeByTopic(FileModel file) async {
    return organize(file, type: OrganizationType.byTopic);
  }

  /// Organise par importance
  Future<void> organizeByImportance(FileModel file) async {
    return organize(file, type: OrganizationType.byImportance);
  }

  /// Organise de façon hiérarchique
  Future<void> organizeHierarchically(FileModel file) async {
    return organize(file, type: OrganizationType.hierarchical);
  }

  /// Organise alphabétiquement
  Future<void> organizeAlphabetically(FileModel file) async {
    return organize(file, type: OrganizationType.alphabetical);
  }

  /// Organise logiquement
  Future<void> organizeLogically(FileModel file) async {
    return organize(file, type: OrganizationType.logical);
  }

  // ========== EXTRACTION ==========

  /// Extrait les informations clés générales
  Future<void> extractKeyInfo(
    FileModel file, {
    List<String>? fields,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _lastResponse = await extractKeyInformationUseCase.execute(
        file.content,
        AppConstants.defaultAiModel,
        specificFields: fields,
      );
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors de l\'extraction: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Extrait uniquement les dates
  Future<void> extractDates(FileModel file) async {
    return extractKeyInfo(file, fields: ['dates importantes']);
  }

  /// Extrait les noms et entités
  Future<void> extractNames(FileModel file) async {
    return extractKeyInfo(file, fields: ['noms', 'entités', 'organisations']);
  }

  /// Extrait les chiffres et statistiques
  Future<void> extractNumbers(FileModel file) async {
    return extractKeyInfo(file, fields: ['chiffres', 'statistiques', 'données numériques']);
  }

  /// Extrait les concepts principaux
  Future<void> extractConcepts(FileModel file) async {
    return extractKeyInfo(file, fields: ['concepts principaux', 'idées clés']);
  }

  /// Extrait les actions et décisions
  Future<void> extractActions(FileModel file) async {
    return extractKeyInfo(file, fields: ['actions', 'décisions', 'recommandations']);
  }

  // ========== ANALYSE ==========

  /// Analyse le sentiment du contenu
  Future<void> analyzeSentiment(FileModel file) async {
    _setLoading(true);
    _clearError();

    try {
      _lastResponse = await analyzeSentimentUseCase.execute(
        file.content,
        AppConstants.defaultAiModel,
      );
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors de l\'analyse: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ========== GÉNÉRATION DE QUESTIONS ==========

  /// Génère des questions de compréhension
  Future<void> generateQuestions(
    FileModel file, {
    int count = 5,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _lastResponse = await generateQuestionsUseCase.execute(
        file.content,
        AppConstants.defaultAiModel,
        questionCount: count,
      );
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors de la génération: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Génère des questions faciles (5 questions)
  Future<void> generateEasyQuestions(FileModel file) async {
    return generateQuestions(file, count: 5);
  }

  /// Génère des questions moyennes (10 questions)
  Future<void> generateMediumQuestions(FileModel file) async {
    return generateQuestions(file, count: 10);
  }

  /// Génère des questions difficiles (15 questions)
  Future<void> generateHardQuestions(FileModel file) async {
    return generateQuestions(file, count: 15);
  }

  // ========== TRADUCTION ==========

  /// Traduit le contenu vers une langue cible
  Future<void> translate(
    FileModel file, {
    required String targetLanguage,
    String sourceLanguage = 'auto',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _lastResponse = await translateContentUseCase.execute(
        file.content,
        AppConstants.defaultAiModel,
        targetLanguage: targetLanguage,
        sourceLanguage: sourceLanguage,
      );
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors de la traduction: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Traduit en anglais
  Future<void> translateToEnglish(FileModel file) async {
    return translate(file, targetLanguage: 'english');
  }

  /// Traduit en espagnol
  Future<void> translateToSpanish(FileModel file) async {
    return translate(file, targetLanguage: 'espagnol');
  }

  /// Traduit en allemand
  Future<void> translateToGerman(FileModel file) async {
    return translate(file, targetLanguage: 'allemand');
  }

  /// Traduit en italien
  Future<void> translateToItalian(FileModel file) async {
    return translate(file, targetLanguage: 'italien');
  }

  /// Traduit en chinois
  Future<void> translateToChinese(FileModel file) async {
    return translate(file, targetLanguage: 'chinois');
  }

  /// Traduit en japonais
  Future<void> translateToJapanese(FileModel file) async {
    return translate(file, targetLanguage: 'japonais');
  }

  /// Traduit en arabe
  Future<void> translateToArabic(FileModel file) async {
    return translate(file, targetLanguage: 'arabe');
  }

  /// Traduit en portugais
  Future<void> translateToPortuguese(FileModel file) async {
    return translate(file, targetLanguage: 'portugais');
  }

  /// Traduit en russe
  Future<void> translateToRussian(FileModel file) async {
    return translate(file, targetLanguage: 'russe');
  }

  // ========== ACTIONS COMBINÉES ==========

  /// Analyse complète : résumé + sentiment + questions
  Future<Map<String, AiResponseModel>> completeAnalysis(FileModel file) async {
    final results = <String, AiResponseModel>{};

    try {
      // Résumé
      await summarize(file);
      if (_lastResponse != null) {
        results['summary'] = _lastResponse!;
      }

      // Sentiment
      await analyzeSentiment(file);
      if (_lastResponse != null) {
        results['sentiment'] = _lastResponse!;
      }

      // Questions
      await generateQuestions(file);
      if (_lastResponse != null) {
        results['questions'] = _lastResponse!;
      }

      return results;
    } catch (e) {
      _setError('Erreur lors de l\'analyse complète: ${e.toString()}');
      rethrow;
    }
  }

  /// Traitement complet : résumé + organisation + extraction
  Future<Map<String, AiResponseModel>> completeProcessing(FileModel file) async {
    final results = <String, AiResponseModel>{};

    try {
      // Résumé structuré
      await summarizeStructured(file);
      if (_lastResponse != null) {
        results['summary'] = _lastResponse!;
      }

      // Organisation
      await organize(file);
      if (_lastResponse != null) {
        results['organization'] = _lastResponse!;
      }

      // Extraction
      await extractKeyInfo(file);
      if (_lastResponse != null) {
        results['extraction'] = _lastResponse!;
      }

      return results;
    } catch (e) {
      _setError('Erreur lors du traitement complet: ${e.toString()}');
      rethrow;
    }
  }

  // ========== MÉTHODES UTILITAIRES ==========

  /// Définit l'état de chargement
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Définit une erreur
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Efface l'erreur
  void _clearError() {
    _errorMessage = null;
  }

  /// Efface la dernière réponse
  void clearLastResponse() {
    _lastResponse = null;
    notifyListeners();
  }

  /// Réinitialise le provider
  void reset() {
    _isLoading = false;
    _errorMessage = null;
    _lastResponse = null;
    notifyListeners();
  }
}