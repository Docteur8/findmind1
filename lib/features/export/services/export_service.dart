//lib/features/export/services/export_service.dart
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/text_utils.dart';

/// Service d'export réel et fonctionnel pour tous les formats.
/// Ce service crée les fichiers exportés localement et les rend disponibles pour le partage.
class RealExportService {
  // ======================================================================
  // =========================== EXPORT TXT ===============================
  // ======================================================================

  /// Exporte du texte brut (.txt)
  Future<String> exportAsTxt(String content, String fileName) async {
    try {
      final file = await _createFile(fileName, 'txt');
      await file.writeAsString(content);
      return file.path;
    } catch (e) {
      throw AppException('Erreur export TXT: $e');
    }
  }

  // ======================================================================
  // =========================== EXPORT JSON ==============================
  // ======================================================================

  /// Exporte du texte en JSON avec métadonnées automatiques
  Future<String> exportAsJson(
    String content,
    String fileName, {
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final jsonData = {
        'content': content,
        'metadata': metadata ??
            {
              'fileName': fileName,
              'exportDate': DateTime.now().toIso8601String(),
              'wordCount': TextUtils.countWords(content),
              'lineCount': TextUtils.countLines(content),
              'charCount': content.length,
            },
      };

      final file = await _createFile(fileName, 'json');
      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
      await file.writeAsString(jsonString);
      return file.path;
    } catch (e) {
      throw AppException('Erreur export JSON: $e');
    }
  }

  // ======================================================================
  // =========================== EXPORT CSV ===============================
  // ======================================================================

  /// Exporte une liste de données sous forme CSV
  Future<String> exportAsCsv(
    List<List<String>> data,
    String fileName, {
    bool includeHeaders = true,
  }) async {
    try {
      final csv = StringBuffer();

      for (var row in data) {
        final escapedRow = row.map((cell) {
          if (cell.contains(',') || cell.contains('"') || cell.contains('\n')) {
            return '"${cell.replaceAll('"', '""')}"';
          }
          return cell;
        }).join(',');
        csv.writeln(escapedRow);
      }

      final file = await _createFile(fileName, 'csv');
      await file.writeAsString(csv.toString());
      return file.path;
    } catch (e) {
      throw AppException('Erreur export CSV: $e');
    }
  }

  // ======================================================================
  // =========================== EXPORT PDF ===============================
  // ======================================================================

  /// Exporte du texte au format PDF (multi-pages, avec titre et pagination)
  Future<String> exportAsPdf(
    String content,
    String fileName, {
    String? title,
  }) async {
    try {
      final pdf = pw.Document();
      final lines = content.split('\n');
      const linesPerPage = 40;

      for (var i = 0; i < lines.length; i += linesPerPage) {
        final pageLines = lines.skip(i).take(linesPerPage).toList();

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (i == 0 && title != null) ...[
                    pw.Header(
                      level: 0,
                      child: pw.Text(
                        title,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 20),
                  ],
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: pageLines
                        .map((line) => pw.Paragraph(
                              text: line.isEmpty ? ' ' : line,
                              style: const pw.TextStyle(fontSize: 12),
                            ))
                        .toList(),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'Page ${(i ~/ linesPerPage) + 1} / ${(lines.length / linesPerPage).ceil()}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              );
            },
          ),
        );
      }

      final file = await _createFile(fileName, 'pdf');
      await file.writeAsBytes(await pdf.save());
      return file.path;
    } catch (e) {
      throw AppException('Erreur export PDF: $e');
    }
  }

  /// Exporte du texte formaté au format PDF avec styles avancés
  Future<String> exportFormattedPdf(
    String content,
    String fileName, {
    String? title,
    Map<String, dynamic>? styles,
  }) async {
    try {
      final pdf = pw.Document();

      // Appliquer les styles
      final pdfTextStyle = _getPdfTextStyle(styles);
      final textAlign = _getPdfTextAlign(styles?['textAlign']);

      // Configuration de la page
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(40),
              child: pw.Column(
                crossAxisAlignment: _getPdfCrossAxis(textAlign),
                children: [
                  // Titre du document
                  if (title != null) ...[
                    pw.Header(
                      level: 0,
                      child: pw.Text(
                        title,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: const PdfColor.fromInt(0xFF000000),
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 20),
                  ],
                  
                  // Contenu formaté
                  pw.Text(
                    content,
                    style: pdfTextStyle,
                    textAlign: textAlign,
                  ),
                  
                  // Pied de page avec numérotation
                  pw.Spacer(),
                  pw.Container(
                    alignment: pw.Alignment.center,
                    child: pw.Text(
                      'Page 1',
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColor.fromInt(0xFF666666),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      final file = await _createFile(fileName, 'pdf');
      await file.writeAsBytes(await pdf.save());
      return file.path;
    } catch (e) {
      throw AppException('Erreur export PDF formaté: $e');
    }
  }

  /// Convertit les styles Flutter en styles PDF
  pw.TextStyle _getPdfTextStyle(Map<String, dynamic>? styles) {
    if (styles == null) {
      return const pw.TextStyle(fontSize: 12);
    }

    return pw.TextStyle(
      fontSize: (styles['fontSize'] as double?) ?? 12,
      fontWeight: (styles['isBold'] as bool?) ?? false 
          ? pw.FontWeight.bold 
          : pw.FontWeight.normal,
      fontStyle: (styles['isItalic'] as bool?) ?? false
          ? pw.FontStyle.italic
          : pw.FontStyle.normal,
    );
  }

  /// Convertit l'alignement Flutter en alignement PDF pour le texte
  pw.TextAlign _getPdfTextAlign(String? align) {
    switch (align) {
      case 'TextAlign.left':
        return pw.TextAlign.left;
      case 'TextAlign.center':
        return pw.TextAlign.center;
      case 'TextAlign.right':
        return pw.TextAlign.right;
      case 'TextAlign.justify':
        return pw.TextAlign.justify;
      default:
        return pw.TextAlign.left;
    }
  }

  /// Convertit l'alignement Flutter en crossAxisAlignment PDF
  pw.CrossAxisAlignment _getPdfCrossAxis(pw.TextAlign textAlign) {
    switch (textAlign) {
      case pw.TextAlign.left:
        return pw.CrossAxisAlignment.start;
      case pw.TextAlign.center:
        return pw.CrossAxisAlignment.center;
      case pw.TextAlign.right:
        return pw.CrossAxisAlignment.end;
      default:
        return pw.CrossAxisAlignment.start;
    }
  }

  // ======================================================================
  // =========================== EXPORT MARKDOWN ==========================
  // ======================================================================

  /// Exporte en format Markdown (.md)
  Future<String> exportAsMarkdown(
    String content,
    String fileName, {
    String? title,
    Map<String, String>? frontMatter,
  }) async {
    try {
      final md = StringBuffer();

      // Métadonnées YAML (facultatif)
      if (frontMatter != null && frontMatter.isNotEmpty) {
        md.writeln('---');
        frontMatter.forEach((key, value) {
          md.writeln('$key: $value');
        });
        md.writeln('---\n');
      }

      if (title != null) {
        md.writeln('# $title\n');
      }

      md.write(content);

      final file = await _createFile(fileName, 'md');
      await file.writeAsString(md.toString());
      return file.path;
    } catch (e) {
      throw AppException('Erreur export Markdown: $e');
    }
  }

  // ======================================================================
  // =========================== EXPORT HTML ==============================
  // ======================================================================

  /// Exporte en HTML (.html)
  Future<String> exportAsHtml(
    String content,
    String fileName, {
    String? title,
    String? css,
  }) async {
    try {
      final html = StringBuffer();

      html.writeln('''
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${title ?? fileName}</title>
  <style>
    ${css ?? _getDefaultCss()}
  </style>
</head>
<body>
''');

      if (title != null) html.writeln('<h1>$title</h1>');

      final paragraphs = content.split('\n\n');
      for (var paragraph in paragraphs) {
        if (paragraph.trim().isNotEmpty) {
          html.writeln('<p>${_escapeHtml(paragraph)}</p>');
        }
      }

      html.writeln('</body></html>');

      final file = await _createFile(fileName, 'html');
      await file.writeAsString(html.toString());
      return file.path;
    } catch (e) {
      throw AppException('Erreur export HTML: $e');
    }
  }

  // ======================================================================
  // =========================== EXPORT RTF ===============================
  // ======================================================================

  /// Exporte du texte en format RTF (compatible Word)
  Future<String> exportAsRtf(
    String content,
    String fileName, {
    String? title,
  }) async {
    try {
      final rtf = StringBuffer();

      rtf.writeln(r'{\rtf1\ansi\deff0');
      rtf.writeln(r'{\fonttbl{\f0 Arial;}}');

      if (title != null) {
        rtf.writeln(r'\pard\fs28\b ${_escapeRtf(title)}\b0\par\par');
      }

      final lines = content.split('\n');
      for (var line in lines) {
        if (line.trim().isEmpty) {
          rtf.writeln(r'\par');
        } else {
          rtf.writeln(r'\pard\fs24 ${_escapeRtf(line)}\par');
        }
      }

      rtf.writeln('}');

      final file = await _createFile(fileName, 'rtf');
      await file.writeAsString(rtf.toString());
      return file.path;
    } catch (e) {
      throw AppException('Erreur export RTF: $e');
    }
  }

  // ======================================================================
  // =========================== PARTAGE ==================================
  // ======================================================================

  /// Partage un fichier exporté via le système natif
  Future<void> shareFile(String filePath, {String? text}) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw AppException('Le fichier à partager est introuvable.');
      }

      final result = await Share.shareXFiles([XFile(filePath)], text: text);

      if (result.status == ShareResultStatus.unavailable) {
        throw AppException('Partage non disponible sur cette plateforme.');
      }
    } catch (e) {
      throw AppException('Erreur lors du partage: $e');
    }
  }

  /// Partage du texte brut
  Future<void> shareText(String text, {String? subject}) async {
    try {
      await Share.share(text, subject: subject);
    } catch (e) {
      throw AppException('Erreur lors du partage: $e');
    }
  }

  // ======================================================================
  // =========================== UTILITAIRES ==============================
  // ======================================================================

  /// Crée un fichier avec un nom unique dans un dossier dédié
  Future<File> _createFile(String baseName, String extension) async {
    final cleanName = baseName
        .replaceAll(RegExp(r'[^\w\s-]'), '_')
        .replaceAll(RegExp(r'\s+'), '_');

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${cleanName}_$timestamp.$extension';

    Directory directory;
    if (Platform.isAndroid || Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    } else {
      directory = await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
    }

    final exportDir = Directory('${directory.path}/FindMind_Exports');
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    return File('${exportDir.path}/$fileName');
  }

  /// Protège les caractères spéciaux pour HTML
  String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  /// Protège les caractères spéciaux pour RTF
  String _escapeRtf(String text) {
    return text
        .replaceAll(r'\', r'\\')
        .replaceAll('{', r'\{')
        .replaceAll('}', r'\}');
  }

  /// Feuille de style par défaut pour les exports HTML
  String _getDefaultCss() => '''
      body {
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        line-height: 1.6;
        max-width: 800px;
        margin: 0 auto;
        padding: 20px;
        color: #333;
        background-color: #f5f5f5;
      }
      h1 {
        color: #0066cc;
        border-bottom: 3px solid #0066cc;
        padding-bottom: 10px;
      }
      p {
        margin: 15px 0;
        text-align: justify;
      }
      @media print {
        body {
          background-color: white;
        }
      }
    ''';

  // ======================================================================
  // =========================== EXPORT MULTIPLE ==========================
  // ======================================================================

  /// Exporte le contenu dans tous les formats pris en charge
  Future<Map<String, String>> exportAllFormats(
    String content,
    String fileName,
  ) async {
    final exports = <String, String>{};
    try {
      exports['txt'] = await exportAsTxt(content, fileName);
      exports['json'] = await exportAsJson(content, fileName);
      exports['md'] = await exportAsMarkdown(content, fileName);
      exports['html'] = await exportAsHtml(content, fileName);
      exports['rtf'] = await exportAsRtf(content, fileName);
      exports['pdf'] = await exportAsPdf(content, fileName);
    } catch (e) {
      throw AppException('Erreur export multiple: $e');
    }
    return exports;
  }
}