//lib/features/export/providers/export_provider.dart
import 'package:flutter/material.dart';

import '../services/export_service.dart';

/// Provider pour la gestion des exports
class ExportProvider with ChangeNotifier {
  final RealExportService _exportService = RealExportService();

  bool _isExporting = false;
  String? _errorMessage;
  String? _lastExportedPath;

  // Getters
  bool get isExporting => _isExporting;
  String? get errorMessage => _errorMessage;
  String? get lastExportedPath => _lastExportedPath;

  // ========== EXPORTS PAR FORMAT ==========

  /// Exporte en TXT
  Future<String?> exportAsTxt(String content, String fileName) async {
    return _executeExport(() => _exportService.exportAsTxt(content, fileName));
  }

  /// Exporte en PDF
  Future<String?> exportAsPdf(
    String content,
    String fileName, {
    String? title,
  }) async {
    return _executeExport(
      () => _exportService.exportAsPdf(content, fileName, title: title),
    );
  }

  /// Exporte en JSON
  Future<String?> exportAsJson(
    String content,
    String fileName, {
    Map<String, dynamic>? metadata,
  }) async {
    return _executeExport(
      () => _exportService.exportAsJson(content, fileName, metadata: metadata),
    );
  }

  /// Exporte en Markdown
  Future<String?> exportAsMarkdown(
    String content,
    String fileName, {
    String? title,
    Map<String, String>? frontMatter,
  }) async {
    return _executeExport(
      () => _exportService.exportAsMarkdown(
        content,
        fileName,
        title: title,
        frontMatter: frontMatter,
      ),
    );
  }

  /// Exporte en HTML
  Future<String?> exportAsHtml(
    String content,
    String fileName, {
    String? title,
    String? css,
  }) async {
    return _executeExport(
      () => _exportService.exportAsHtml(
        content,
        fileName,
        title: title,
        css: css,
      ),
    );
  }

  /// Exporte un document formaté en PDF
  Future<String?> exportFormattedPdf(
    String content,
    String fileName, {
    String? title,
    Map<String, dynamic>? styles,
  }) async {
    return _executeExport(
      () => _exportService.exportFormattedPdf(
        content,
        fileName,
        title: title,
        styles: styles,
      ),
    );
  }

  /// Exporte en RTF
  Future<String?> exportAsRtf(
    String content,
    String fileName, {
    String? title,
  }) async {
    return _executeExport(
      () => _exportService.exportAsRtf(content, fileName, title: title),
    );
  }

  /// Exporte en CSV
  Future<String?> exportAsCsv(
    List<List<String>> data,
    String fileName, {
    bool includeHeaders = true,
  }) async {
    return _executeExport(
      () => _exportService.exportAsCsv(
        data,
        fileName,
        includeHeaders: includeHeaders,
      ),
    );
  }

  // ========== EXPORT MULTIPLE ==========

  /// Exporte dans tous les formats
  Future<Map<String, String>?> exportAllFormats(
    String content,
    String fileName,
  ) async {
    _setExporting(true);
    _clearError();

    try {
      final result = await _exportService.exportAllFormats(content, fileName);
      notifyListeners();
      return result;
    } catch (e) {
      _setError('Erreur export multiple: ${e.toString()}');
      return null;
    } finally {
      _setExporting(false);
    }
  }

  // ========== PARTAGE ==========

  /// Partage un fichier
  Future<void> shareFile(String filePath, {String? text}) async {
    try {
      await _exportService.shareFile(filePath, text: text);
    } catch (e) {
      _setError('Erreur de partage: ${e.toString()}');
      rethrow;
    }
  }

  /// Partage du texte
  Future<void> shareText(String text, {String? subject}) async {
    try {
      await _exportService.shareText(text, subject: subject);
    } catch (e) {
      _setError('Erreur de partage: ${e.toString()}');
      rethrow;
    }
  }

  // ========== MÉTHODES PRIVÉES ==========

  /// Exécute un export avec gestion d'état
  Future<String?> _executeExport(Future<String> Function() exportFn) async {
    _setExporting(true);
    _clearError();

    try {
      final path = await exportFn();
      _lastExportedPath = path;
      notifyListeners();
      return path;
    } catch (e) {
      _setError('Erreur d\'export: ${e.toString()}');
      return null;
    } finally {
      _setExporting(false);
    }
  }

  /// Définit l'état d'export
  void _setExporting(bool value) {
    _isExporting = value;
    notifyListeners();
  }

  /// Définit une erreur
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Efface l'erreur
  void _clearError() {
    _errorMessage = null;
  }

  /// Efface le dernier chemin exporté
  void clearLastExport() {
    _lastExportedPath = null;
    notifyListeners();
  }

  /// Réinitialise le provider
  void reset() {
    _isExporting = false;
    _errorMessage = null;
    _lastExportedPath = null;
    notifyListeners();
  }
}
