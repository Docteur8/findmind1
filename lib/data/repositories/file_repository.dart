//lib/data/repositories/file_repository.dart
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/interfaces/file_repository_interface.dart';
import '../models/file_model.dart';
import '../../core/utils/file_utils.dart';
import '../../core/errors/app_exception.dart';

/// Repository pour la gestion des fichiers
class FileRepository implements FileRepositoryInterface {
  @override
  Future<FileModel> importFile() async {
    try {
      // Sélection du fichier
      final platformFile = await FileUtils.pickFile();

      if (platformFile == null) {
        throw FileException('Aucun fichier sélectionné');
      }

      // Validation du fichier
      if (!FileUtils.validateFile(platformFile)) {
        throw FileException('Le fichier sélectionné n\'est pas valide');
      }

      // Lecture du contenu
      final content = await FileUtils.readFileContent(platformFile);

      // Création du modèle de fichier
      return FileModel.fromPlatformFile(platformFile, content);
    } on FileException {
      rethrow;
    } catch (e) {
      throw FileException('Erreur lors de l\'importation: ${e.toString()}');
    }
  }

  @override
  Future<void> exportFile(String content, String fileName) async {
    try {
      // Obtention du répertoire de téléchargement
      final directory = await _getExportDirectory();

      // Nettoyage du nom de fichier
      final sanitizedFileName = FileUtils.sanitizeFileName(fileName);

      // Création du fichier
      final file = File('${directory.path}/$sanitizedFileName');

      // Écriture du contenu
      await file.writeAsString(content);
    } on FileSystemException catch (e) {
      throw FileException('Erreur d\'écriture du fichier: ${e.message}');
    } catch (e) {
      throw FileException('Erreur lors de l\'export: ${e.toString()}');
    }
  }

  @override
  Future<List<FileModel>> getRecentFiles() async {
    try {
      // Récupération du répertoire de l'application
      final directory = await _getAppDirectory();
      final recentFilesDir = Directory('${directory.path}/recent_files');

      // Si le répertoire n'existe pas, retourner une liste vide
      if (!await recentFilesDir.exists()) {
        return [];
      }

      // Liste des fichiers
      final files = await recentFilesDir.list().toList();
      final fileModels = <FileModel>[];

      for (var fileEntity in files) {
        if (fileEntity is File) {
          try {
            final content = await fileEntity.readAsString();
            final stat = await fileEntity.stat();
            final fileName = fileEntity.path.split('/').last;

            // Création d'un PlatformFile fictif pour la conversion
            final platformFile = PlatformFile(
              name: fileName,
              size: stat.size,
              path: fileEntity.path,
            );

            fileModels.add(FileModel.fromPlatformFile(platformFile, content));
          } catch (e) {
            // Ignorer les fichiers qui ne peuvent pas être lus
            continue;
          }
        }
      }

      // Tri par date de modification (plus récent en premier)
      fileModels.sort((a, b) => b.lastModified.compareTo(a.lastModified));

      return fileModels;
    } catch (e) {
      throw FileException(
        'Erreur lors de la récupération des fichiers récents: ${e.toString()}',
      );
    }
  }

  /// Sauvegarde un fichier dans les fichiers récents
  Future<void> saveToRecentFiles(FileModel file) async {
    try {
      final directory = await _getAppDirectory();
      final recentFilesDir = Directory('${directory.path}/recent_files');

      // Création du répertoire si nécessaire
      if (!await recentFilesDir.exists()) {
        await recentFilesDir.create(recursive: true);
      }

      // Génération d'un nom unique
      final fileName = FileUtils.generateUniqueFileName(
        FileUtils.getFileNameWithoutExtension(file.name),
        FileUtils.getFileExtension(file.name),
      );

      // Sauvegarde du fichier
      final savedFile = File('${recentFilesDir.path}/$fileName');
      await savedFile.writeAsString(file.content);
    } catch (e) {
      throw FileException('Erreur lors de la sauvegarde: ${e.toString()}');
    }
  }

  /// Supprime un fichier des fichiers récents
  Future<void> deleteRecentFile(String fileId) async {
    try {
      final directory = await _getAppDirectory();
      final recentFilesDir = Directory('${directory.path}/recent_files');

      if (!await recentFilesDir.exists()) return;

      final files = await recentFilesDir.list().toList();

      for (var fileEntity in files) {
        if (fileEntity is File) {
          final fileName = fileEntity.path.split('/').last;
          if (fileName.contains(fileId)) {
            await fileEntity.delete();
            return;
          }
        }
      }
    } catch (e) {
      throw FileException('Erreur lors de la suppression: ${e.toString()}');
    }
  }

  /// Obtient le répertoire d'export selon la plateforme
  Future<Directory> _getExportDirectory() async {
    if (Platform.isAndroid || Platform.isIOS) {
      // Pour mobile, utiliser le répertoire documents
      return await getApplicationDocumentsDirectory();
    } else {
      // Pour desktop, utiliser le répertoire téléchargements
      return await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
    }
  }

  /// Obtient le répertoire de l'application
  Future<Directory> _getAppDirectory() async {
    return await getApplicationDocumentsDirectory();
  }
}
