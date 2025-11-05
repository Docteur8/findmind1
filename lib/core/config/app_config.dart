//lib/core/config/app_config.dart
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static late SharedPreferences prefs;

  static Future<void> initialize() async {
    prefs = await SharedPreferences.getInstance();
  }

  static const String appName = 'FileMind';
  static const String version = '1.0.0';
  static const bool isDebug = true;
}
