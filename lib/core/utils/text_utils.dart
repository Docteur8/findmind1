//lib/core/utils/text_utils.dart
import 'dart:convert';

/// Utilitaires pour la manipulation de texte
class TextUtils {
  /// Tronque un texte avec des points de suspension
  static String truncateWithEllipsis(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Compte le nombre de mots dans un texte
  static int countWords(String text) {
    if (text.isEmpty) return 0;
    return text
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;
  }

  /// Formate la taille d'un fichier en format lisible
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1073741824) return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    return '${(bytes / 1073741824).toStringAsFixed(1)} GB';
  }

  /// Vérifie si le contenu est au format JSON valide
  static bool isJson(String content) {
    try {
      final decoded = json.decode(content);
      return decoded is Map || decoded is List;
    } catch (_) {
      return false;
    }
  }

  /// Vérifie si le contenu est au format CSV
  static bool isCsv(String content) {
    final lines = content.split('\n');
    if (lines.length < 2) return false;

    // Vérifie si toutes les lignes ont le même nombre de colonnes
    final firstLineColumns = lines[0].split(',').length;
    return lines.every(
      (line) =>
          line.trim().isEmpty || line.split(',').length == firstLineColumns,
    );
  }

  /// Nettoie un texte en supprimant les espaces superflus
  static String cleanText(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Extrait les N premiers mots d'un texte
  static String extractFirstWords(String text, int wordCount) {
    final words = text.trim().split(RegExp(r'\s+'));
    if (words.length <= wordCount) return text;
    return '${words.take(wordCount).join(' ')}...';
  }

  /// Compte le nombre de lignes dans un texte
  static int countLines(String text) {
    if (text.isEmpty) return 0;
    return text.split('\n').where((line) => line.trim().isNotEmpty).length;
  }

  /// Capitalise la première lettre d'un texte
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
