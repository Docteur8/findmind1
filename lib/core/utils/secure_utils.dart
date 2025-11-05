//lib/core/utils/secure_utils.dart
import 'dart:convert';
import 'dart:math';

import '../errors/app_exception.dart';

class SecureUtils {
  static String encryptApiKey(String apiKey) {
    // Simple base64 encoding for demonstration
    // In production, use proper encryption like AES
    final bytes = utf8.encode(apiKey);
    return base64.encode(bytes);
  }

  static String decryptApiKey(String encryptedKey) {
    try {
      final bytes = base64.decode(encryptedKey);
      return utf8.decode(bytes);
    } catch (_) {
      throw AppException('Clé API invalide');
    }
  }

  static String generateSessionId() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }
}
