//lib/features/settings/providers/settings_provider.dart
import 'package:flutter/material.dart';
import '../../../data/models/user_preferences_model.dart';
import '../services/preferences_service.dart';
import '../../../core/constants/api_constants.dart';
import '../../../data/datasources/api_client.dart';

/// Provider pour la gestion des paramètres de l'application
class SettingsProvider with ChangeNotifier {
  final PreferencesService preferencesService;

  SettingsProvider({required this.preferencesService}) {
    _loadPreferences();
  }

  // État du provider
  UserPreferencesModel _preferences = UserPreferencesModel.defaults();
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserPreferencesModel get preferences => _preferences;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ThemeMode get currentThemeMode => _preferences.themeMode;
  bool get autoSave => _preferences.autoSave;
  bool get autoSummarize => _preferences.autoSummarize;
  bool get analyticsEnabled => _preferences.analyticsEnabled;
  String get aiModel => _preferences.aiModel;
  String get aiProvider => _preferences.aiProvider;
  List<String> get recentFiles => _preferences.recentFiles;
  int get maxTokens => _preferences.maxTokens;
  double get temperature => _preferences.temperature;

  /// Charge les préférences au démarrage
  Future<void> _loadPreferences() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _preferences = await preferencesService.getPreferences();
    } catch (e) {
      _errorMessage =
          'Erreur lors du chargement des préférences: ${e.toString()}';
      _preferences = UserPreferencesModel.defaults();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Teste la validité de la clé API
  Future<bool> testApiKey() async {
    if (!_preferences.isApiKeyValid) return false;

    try {
      final apiClient = ApiClient(
        baseUrl: ApiConstants.getBaseUrl(_preferences.aiProvider),
        apiKey: _preferences.apiKey,
        provider: _preferences.aiProvider,
      );

      // Test simple avec une requête de modèles
      await apiClient.get('/models');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Sauvegarde la clé API
  Future<void> saveApiKey(String apiKey) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(apiKey: apiKey);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage =
          'Erreur lors de la sauvegarde de la clé API: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }
  

  /// Définit le mode de thème
  Future<void> setThemeMode(ThemeMode themeMode) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(themeMode: themeMode);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la sauvegarde du thème: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Définit le modèle IA
  Future<void> setAiModel(String aiModel) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(aiModel: aiModel);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage =
          'Erreur lors de la sauvegarde du modèle IA: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Définit le fournisseur IA
  Future<void> setAiProvider(String aiProvider) async {
    _errorMessage = null;

    try {
      // Réinitialiser le modèle si le fournisseur change
      final models = ApiConstants.getSupportedModels(aiProvider);
      final newModel = models.isNotEmpty ? models.first : '';

      _preferences = _preferences.copyWith(
        aiProvider: aiProvider,
        aiModel: newModel,
      );
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage =
          'Erreur lors de la sauvegarde du fournisseur IA: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Active/désactive la sauvegarde automatique
  Future<void> setAutoSave(bool autoSave) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(autoSave: autoSave);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la sauvegarde: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Active/désactive le résumé automatique
  Future<void> setAutoSummarize(bool autoSummarize) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(autoSummarize: autoSummarize);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la sauvegarde: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Active/désactive l'analytique
  Future<void> setAnalyticsEnabled(bool analyticsEnabled) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(analyticsEnabled: analyticsEnabled);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la sauvegarde: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Définit le nombre maximum de tokens
  Future<void> setMaxTokens(int maxTokens) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(maxTokens: maxTokens);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la sauvegarde: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Définit la température
  Future<void> setTemperature(double temperature) async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(temperature: temperature);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la sauvegarde: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Ajoute un fichier aux fichiers récents
  Future<void> addRecentFile(String filePath) async {
    _errorMessage = null;

    try {
      final recentFiles = List<String>.from(_preferences.recentFiles);

      // Supprime le fichier s'il existe déjà
      recentFiles.remove(filePath);

      // Ajoute le fichier en première position
      recentFiles.insert(0, filePath);

      // Limite à 20 fichiers récents
      if (recentFiles.length > 20) {
        recentFiles.removeLast();
      }

      _preferences = _preferences.copyWith(recentFiles: recentFiles);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'ajout du fichier: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Supprime un fichier des fichiers récents
  Future<void> removeRecentFile(String filePath) async {
    _errorMessage = null;

    try {
      final recentFiles = List<String>.from(_preferences.recentFiles);
      recentFiles.remove(filePath);

      _preferences = _preferences.copyWith(recentFiles: recentFiles);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Efface tous les fichiers récents
  Future<void> clearRecentFiles() async {
    _errorMessage = null;

    try {
      _preferences = _preferences.copyWith(recentFiles: []);
      await preferencesService.savePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'effacement: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Efface le cache de l'application
  Future<void> clearCache() async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      // Effacer les fichiers récents
      await clearRecentFiles();
      
      // TODO: Implémenter la suppression des fichiers temporaires
      // Cette fonctionnalité nécessiterait l'accès au système de fichiers
      
      await Future.delayed(const Duration(seconds: 1)); // Simulation
    } catch (e) {
      _errorMessage = 'Erreur lors du nettoyage du cache: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Réinitialise tous les paramètres
  Future<void> resetToDefaults() async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      _preferences = UserPreferencesModel.defaults();
      await preferencesService.savePreferences(_preferences);
    } catch (e) {
      _errorMessage = 'Erreur lors de la réinitialisation: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Récupère les préférences (pour usage externe)
  Future<UserPreferencesModel> getPreferences() async {
    try {
      return await preferencesService.getPreferences();
    } catch (e) {
      _errorMessage = 'Erreur lors de la récupération: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  /// Obtient le nom complet du modèle IA
  String getAiModelDisplayName() {
    switch (_preferences.aiModel) {
      case 'gpt-4':
        return 'GPT-4 (Plus puissant)';
      case 'gpt-3.5-turbo':
        return 'GPT-3.5 Turbo (Rapide)';
      case 'mistral-medium':
        return 'Mistral Medium';
      case 'mistral-large':
        return 'Mistral Large';
      case 'claude-3-sonnet-20240229':
        return 'Claude 3 Sonnet';
      case 'claude-3-opus-20240229':
        return 'Claude 3 Opus';
      case 'deepseek-chat':
        return 'DeepSeek Chat';
      default:
        return _preferences.aiModel;
    }
  }

  /// Obtient le nom du fournisseur IA
  String getAiProviderDisplayName() {
    switch (_preferences.aiProvider) {
      case ApiConstants.openAI:
        return 'OpenAI';
      case ApiConstants.mistralAI:
        return 'Mistral AI';
      case ApiConstants.anthropic:
        return 'Anthropic';
      case ApiConstants.deepSeek:
        return 'DeepSeek';
      default:
        return _preferences.aiProvider;
    }
  }

  /// Efface le message d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Rafraîchit les préférences
  Future<void> refresh() async {
    await _loadPreferences();
  }

}