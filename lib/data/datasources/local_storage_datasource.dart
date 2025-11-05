//lib/data/datasources/local_storage_datasource.dart
import '../../core/config/app_config.dart';

class LocalStorageDataSource {
  Future<void> saveString(String key, String value) async {
    await AppConfig.prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    return AppConfig.prefs.getString(key);
  }

  Future<void> saveBool(String key, bool value) async {
    await AppConfig.prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    return AppConfig.prefs.getBool(key);
  }

  Future<void> saveStringList(String key, List<String> value) async {
    await AppConfig.prefs.setStringList(key, value);
  }

  Future<List<String>?> getStringList(String key) async {
    return AppConfig.prefs.getStringList(key);
  }

  Future<void> remove(String key) async {
    await AppConfig.prefs.remove(key);
  }

  Future<void> clear() async {
    await AppConfig.prefs.clear();
  }
}
