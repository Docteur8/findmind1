//lib/core/constants/app_constants.dart
class AppConstants {
  static const String appName = 'FileMind';
  static const String appVersion = '1.0.0';
  static const String defaultAiModel = 'gpt-3.5-turbo';

  // Supported file extensions
  static const List<String> supportedFileExtensions = [
    'txt',
    'csv',
    'json',
    'docx',
    'pdf',
    'md',
  ];

  // Max file size in bytes (10MB)
  static const int maxFileSize = 10 * 1024 * 1024;

  // Animation durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration typingIndicatorDuration = Duration(milliseconds: 500);

  // Default AI settings
  static const int defaultMaxTokens = 2000;
  static const double defaultTemperature = 0.7;
}

class StorageKeys {
  static const String apiKey = 'ai_api_key';
  static const String themeMode = 'theme_mode';
  static const String recentFiles = 'recent_files';
  static const String userPreferences = 'user_preferences';
  static const String aiProvider = 'ai_provider';
  static const String aiModel = 'ai_model';
  static const String analyticsEnabled = 'analytics_enabled';
  static const String autoSummarize = 'auto_summarize';
  static const String maxTokens = 'max_tokens';
  static const String temperature = 'temperature';
}