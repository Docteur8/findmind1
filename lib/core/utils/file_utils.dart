//lib/core/utils/file_utils.dart
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

/// Utilitaires pour la gestion des fichiers
class FileUtils {
  /// Sélectionne un fichier depuis le système de fichiers
  static Future<PlatformFile?> pickFile({
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions:
            allowedExtensions ?? AppConstants.supportedFileExtensions,
        allowMultiple: allowMultiple,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Vérification de la taille du fichier
        if (file.size > AppConstants.maxFileSize) {
          throw FileException(
            'Le fichier est trop volumineux. Taille maximale: ${_formatBytes(AppConstants.maxFileSize)}',
          );
        }

        return file;
      }
      return null;
    } on FileSystemException catch (e) {
      throw FileException('Erreur d\'accès au fichier: ${e.message}');
    } catch (e) {
      throw AppException(
        'Erreur lors de la sélection du fichier: ${e.toString()}',
      );
    }
  }

  /// Récupère l'extension d'un fichier
  static String getFileExtension(String fileName) {
    return path.extension(fileName).toLowerCase().replaceAll('.', '');
  }

  /// Vérifie si le type de fichier est supporté
  static bool isSupportedFileType(String fileName) {
    final ext = getFileExtension(fileName);
    return AppConstants.supportedFileExtensions.contains(ext);
  }

  /// Récupère le nom du fichier sans l'extension
  static String getFileNameWithoutExtension(String fileName) {
    return path.basenameWithoutExtension(fileName);
  }

  /// Lit le contenu d'un fichier PlatformFile
  static Future<String> readFileContent(PlatformFile platformFile) async {
    try {
      // Si le fichier a des bytes disponibles
      if (platformFile.bytes != null) {
        return String.fromCharCodes(platformFile.bytes!);
      }

      // Sinon, lire depuis le chemin
      if (platformFile.path != null) {
        final file = File(platformFile.path!);
        return await file.readAsString();
      }

      throw FileException('Impossible de lire le contenu du fichier');
    } catch (e) {
      throw FileException(
        'Erreur lors de la lecture du fichier: ${e.toString()}',
      );
    }
  }

  /// Valide un fichier avant import
  static bool validateFile(PlatformFile file) {
    // Vérification du nom
    if (file.name.isEmpty) return false;

    // Vérification de l'extension
    if (!isSupportedFileType(file.name)) return false;

    // Vérification de la taille
    if (file.size > AppConstants.maxFileSize) return false;

    return true;
  }

  /// Formate la taille en bytes en format lisible
  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1073741824) return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    return '${(bytes / 1073741824).toStringAsFixed(1)} GB';
  }

  /// Génère un nom de fichier unique avec timestamp
  static String generateUniqueFileName(String baseName, String extension) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${baseName}_$timestamp.$extension';
  }

  /// Nettoie un nom de fichier en supprimant les caractères invalides
  static String sanitizeFileName(String fileName) {
    return fileName.replaceAll(RegExp(r'[^\w\s.-]'), '_');
  }
}
