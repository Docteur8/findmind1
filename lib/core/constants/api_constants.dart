//lib/core/constants/api_constants.dart
class ApiConstants {
  static const String openAIBaseUrl = 'https://api.openai.com/v1';
  static const String mistralBaseUrl = 'https://api.mistral.ai/v1';
  static const String anthropicBaseUrl = 'https://api.anthropic.com/v1';
  static const String deepSeekBaseUrl = 'https://api.deepseek.com/v1';

  // Endpoints
  static const String chatCompletions = '/chat/completions';
  static const String completions = '/completions';
  static const String messages = '/messages';

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
  };

  // Models
  static const String gpt4 = 'gpt-4';
  static const String gpt35Turbo = 'gpt-3.5-turbo';
  static const String mistralMedium = 'mistral-medium';
  static const String mistralLarge = 'mistral-large';
  static const String claude3Opus = 'claude-3-opus-20240229';
  static const String claude3Sonnet = 'claude-3-sonnet-20240229';
  static const String deepSeekChat = 'deepseek-chat';

  // AI Providers
  static const String openAI = 'openai';
  static const String mistralAI = 'mistral';
  static const String anthropic = 'anthropic';
  static const String deepSeek = 'deepseek';

  static String getBaseUrl(String provider) {
    switch (provider) {
      case openAI:
        return openAIBaseUrl;
      case mistralAI:
        return mistralBaseUrl;
      case anthropic:
        return anthropicBaseUrl;
      case deepSeek:
        return deepSeekBaseUrl;
      default:
        return openAIBaseUrl;
    }
  }

  static List<String> getSupportedModels(String provider) {
    switch (provider) {
      case openAI:
        return [gpt35Turbo, gpt4];
      case mistralAI:
        return [mistralMedium, mistralLarge];
      case anthropic:
        return [claude3Sonnet, claude3Opus];
      case deepSeek:
        return [deepSeekChat];
      default:
        return [gpt35Turbo];
    }
  }

  static Map<String, String> getHeaders(String provider, String apiKey) {
    final headers = Map<String, String>.from(ApiConstants.headers);
    
    switch (provider) {
      case openAI:
        headers['Authorization'] = 'Bearer $apiKey';
        break;
      case mistralAI:
        headers['Authorization'] = 'Bearer $apiKey';
        break;
      case anthropic:
        headers['x-api-key'] = apiKey;
        headers['anthropic-version'] = '2023-06-01';
        break;
      case deepSeek:
        headers['Authorization'] = 'Bearer $apiKey';
        break;
      default:
        headers['Authorization'] = 'Bearer $apiKey';
    }
    
    return headers;
  }
}