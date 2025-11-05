//lib/features/file_manager/services/file_parser_service.dart
import 'dart:convert';
import '../../../core/errors/app_exception.dart';

/// Service pour parser différents types de fichiers
class FileParserService {
  /// Parse un fichier CSV et retourne une représentation structurée
  String parseCsv(String content) {
    try {
      final lines = content.split('\n');
      if (lines.isEmpty) return content;

      final buffer = StringBuffer();
      buffer.writeln('=== Fichier CSV ===\n');

      // En-têtes
      final headers = _parseCsvLine(lines[0]);
      buffer.writeln('Colonnes: ${headers.join(', ')}');
      buffer.writeln('Nombre de lignes: ${lines.length - 1}\n');

      // Aperçu des données (premières lignes)
      buffer.writeln('--- Aperçu des données ---');
      for (var i = 0; i < lines.length && i < 6; i++) {
        final values = _parseCsvLine(lines[i]);
        buffer.writeln(values.join(' | '));
      }

      if (lines.length > 6) {
        buffer.writeln('... (${lines.length - 6} autres lignes)');
      }

      return buffer.toString();
    } catch (e) {
      throw FileException('Erreur lors du parsing CSV: ${e.toString()}');
    }
  }

  /// Parse un fichier JSON et retourne une représentation lisible
  String parseJson(String content) {
    try {
      final decoded = json.decode(content);
      final encoder = JsonEncoder.withIndent('  ');

      final buffer = StringBuffer();
      buffer.writeln('=== Fichier JSON ===\n');

      if (decoded is Map) {
        buffer.writeln('Type: Objet');
        buffer.writeln('Propriétés: ${decoded.keys.length}\n');
        buffer.writeln('--- Contenu ---');
      } else if (decoded is List) {
        buffer.writeln('Type: Liste');
        buffer.writeln('Éléments: ${decoded.length}\n');
        buffer.writeln('--- Contenu ---');
      }

      buffer.writeln(encoder.convert(decoded));
      return buffer.toString();
    } catch (e) {
      throw FileException('Erreur lors du parsing JSON: ${e.toString()}');
    }
  }

  /// Parse un fichier texte simple
  String parseText(String content) {
    final buffer = StringBuffer();
    buffer.writeln('=== Fichier Texte ===\n');

    final lines = content.split('\n');
    final words = content.split(RegExp(r'\s+'));
    final chars = content.length;

    buffer.writeln('Statistiques:');
    buffer.writeln('- Lignes: ${lines.length}');
    buffer.writeln('- Mots: ${words.length}');
    buffer.writeln('- Caractères: $chars\n');
    buffer.writeln('--- Contenu ---');
    buffer.writeln(content);

    return buffer.toString();
  }

  /// Parse un fichier Markdown
  String parseMarkdown(String content) {
    final buffer = StringBuffer();
    buffer.writeln('=== Fichier Markdown ===\n');

    final lines = content.split('\n');
    int headings = 0;
    int lists = 0;
    int codeBlocks = 0;

    for (var line in lines) {
      if (line.startsWith('#')) headings++;
      if (line.trim().startsWith('-') || line.trim().startsWith('*')) lists++;
      if (line.trim().startsWith('```')) codeBlocks++;
    }

    buffer.writeln('Statistiques:');
    buffer.writeln('- Titres: $headings');
    buffer.writeln('- Listes: $lists');
    buffer.writeln('- Blocs de code: ${codeBlocks ~/ 2}\n');
    buffer.writeln('--- Contenu ---');
    buffer.writeln(content);

    return buffer.toString();
  }

  /// Détecte et parse automatiquement selon le contenu
  String parseAuto(String content, String fileName) {
    try {
      // Détection JSON
      if (_isJsonContent(content)) {
        return parseJson(content);
      }

      // Détection CSV
      if (_isCsvContent(content)) {
        return parseCsv(content);
      }

      // Détection Markdown
      if (_isMarkdownContent(content) || fileName.endsWith('.md')) {
        return parseMarkdown(content);
      }

      // Par défaut, texte simple
      return parseText(content);
    } catch (e) {
      // En cas d'erreur, retourner le contenu brut
      return content;
    }
  }

  /// Extrait un résumé du contenu
  String extractSummary(String content, {int maxLength = 200}) {
    final cleaned = content.trim();
    if (cleaned.length <= maxLength) return cleaned;

    // Trouve la fin de phrase la plus proche
    final cutoff = cleaned.substring(0, maxLength);
    final lastPeriod = cutoff.lastIndexOf('.');
    final lastExclamation = cutoff.lastIndexOf('!');
    final lastQuestion = cutoff.lastIndexOf('?');

    final endSentence = [
      lastPeriod,
      lastExclamation,
      lastQuestion,
    ].reduce((a, b) => a > b ? a : b);

    if (endSentence > 0) {
      return '${cleaned.substring(0, endSentence + 1)}...';
    }

    return '${cleaned.substring(0, maxLength)}...';
  }

  /// Convertit le contenu en structure de données
  Map<String, dynamic> toStructuredData(String content, String fileType) {
    switch (fileType.toLowerCase()) {
      case 'json':
        try {
          return {'data': json.decode(content), 'type': 'json'};
        } catch (e) {
          return {'data': content, 'type': 'text', 'error': e.toString()};
        }

      case 'csv':
        final lines = content.split('\n');
        final headers = _parseCsvLine(lines[0]);
        final rows = lines.skip(1).map((line) => _parseCsvLine(line)).toList();
        return {
          'data': {'headers': headers, 'rows': rows},
          'type': 'csv',
        };

      default:
        return {'data': content, 'type': 'text'};
    }
  }

  // ========== Méthodes utilitaires privées ==========

  /// Parse une ligne CSV en tenant compte des guillemets
  List<String> _parseCsvLine(String line) {
    final result = <String>[];
    var current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final char = line[i];

      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        result.add(current.toString().trim());
        current = StringBuffer();
      } else {
        current.write(char);
      }
    }

    result.add(current.toString().trim());
    return result;
  }

  /// Vérifie si le contenu est du JSON
  bool _isJsonContent(String content) {
    try {
      json.decode(content);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Vérifie si le contenu est du CSV
  bool _isCsvContent(String content) {
    final lines = content.split('\n');
    if (lines.length < 2) return false;

    final firstLineColumns = lines[0].split(',').length;
    if (firstLineColumns < 2) return false;

    // Vérifie que la majorité des lignes ont le même nombre de colonnes
    int matchingLines = 0;
    for (var i = 1; i < lines.length && i < 10; i++) {
      if (lines[i].split(',').length == firstLineColumns) {
        matchingLines++;
      }
    }

    return matchingLines >= (lines.length < 10 ? lines.length - 1 : 7);
  }

  /// Vérifie si le contenu est du Markdown
  bool _isMarkdownContent(String content) {
    return content.contains(RegExp(r'^#{1,6}\s', multiLine: true)) ||
        content.contains('```') ||
        content.contains(RegExp(r'^\s*[-*]\s', multiLine: true));
  }
}
