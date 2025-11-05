//lib/features/settings/services/preferences_service.dart
import '../../../data/models/user_preferences_model.dart';
import '../../../data/repositories/preferences_repository.dart';

class PreferencesService {
  final PreferencesRepository preferencesRepository;

  PreferencesService({required this.preferencesRepository});

  Future<UserPreferencesModel> getPreferences() async {
    return await preferencesRepository.getPreferences();
  }

  Future<void> savePreferences(UserPreferencesModel preferences) async {
    await preferencesRepository.savePreferences(preferences);
  }

  Future<String> getApiKey() async {
    return await preferencesRepository.getApiKey();
  }

  Future<void> saveApiKey(String apiKey) async {
    await preferencesRepository.saveApiKey(apiKey);
  }
}