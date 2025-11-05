//lib/domain/interfaces/preferences_repository_interface.dart
import '../../data/models/user_preferences_model.dart';

abstract class PreferencesRepositoryInterface {
  Future<UserPreferencesModel> getPreferences();
  Future<void> savePreferences(UserPreferencesModel preferences);
  Future<String> getApiKey();
  Future<void> saveApiKey(String apiKey);
}