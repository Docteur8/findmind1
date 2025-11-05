//lib/data/repositories/preferences_repository.dart
import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../core/utils/secure_utils.dart';
import '../../domain/interfaces/preferences_repository_interface.dart';
import '../models/user_preferences_model.dart';
import '../datasources/local_storage_datasource.dart';

class PreferencesRepository implements PreferencesRepositoryInterface {
  final LocalStorageDataSource dataSource;
  
  PreferencesRepository({required this.dataSource});
  
  @override
  Future<UserPreferencesModel> getPreferences() async {
    final jsonString = await dataSource.getString(StorageKeys.userPreferences);
    if (jsonString != null) {
      try {
        final json = jsonDecode(jsonString);
        return UserPreferencesModel.fromJson(json);
      } catch (e) {
        // En cas d'erreur de parsing, retourner les valeurs par défaut
        return UserPreferencesModel.defaults();
      }
    }
    return UserPreferencesModel.defaults();
  }
  
  @override
  Future<void> savePreferences(UserPreferencesModel preferences) async {
    final jsonString = jsonEncode(preferences.toJson());
    await dataSource.saveString(StorageKeys.userPreferences, jsonString);
    
    // Sauvegarder également les valeurs individuelles pour la rétrocompatibilité
    await saveApiKey(preferences.apiKey);
    await dataSource.saveString(StorageKeys.aiProvider, preferences.aiProvider);
    await dataSource.saveString(StorageKeys.aiModel, preferences.aiModel);
    await dataSource.saveBool(StorageKeys.analyticsEnabled, preferences.analyticsEnabled);
    await dataSource.saveBool(StorageKeys.autoSummarize, preferences.autoSummarize);
    await dataSource.saveString(StorageKeys.maxTokens, preferences.maxTokens.toString());
    await dataSource.saveString(StorageKeys.temperature, preferences.temperature.toString());
  }
  
  @override
  Future<String> getApiKey() async {
    final encrypted = await dataSource.getString(StorageKeys.apiKey);
    if (encrypted != null) {
      try {
        return SecureUtils.decryptApiKey(encrypted);
      } catch (_) {
        return '';
      }
    }
    return '';
  }
  
  @override
  Future<void> saveApiKey(String apiKey) async {
    final encrypted = SecureUtils.encryptApiKey(apiKey);
    await dataSource.saveString(StorageKeys.apiKey, encrypted);
  }
}