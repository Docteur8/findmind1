//lib/features/file_manager/providers/file_provider.dart
import 'package:findmind/features/file_manager/providers/trash_provider.dart';
import 'package:flutter/material.dart';
import '../../../data/models/file_model.dart';
import '../../../domain/usecases/export_file_usecase.dart';
import '../services/file_import_service.dart';
import '../services/file_parser_service.dart';
import '../../../core/errors/app_exception.dart';

/// Provider pour la gestion des fichiers
class FileProvider with ChangeNotifier {
  final FileImportService fileImportService;
  final FileParserService fileParserService;
  final ExportFileUseCase exportFileUseCase;
  final TrashProvider trashProvider; // Ajout du TrashProvider

  FileProvider({
    required this.fileImportService,
    required this.fileParserService,
    required this.exportFileUseCase,
    required this.trashProvider, // Injection du TrashProvider
  }) {
    _loadRecentFiles();
  }

  // État du provider
  List<FileModel> _files = [];
  bool _isLoading = false;
  String? _errorMessage;
  FileModel? _selectedFile;

  // Getters
  List<FileModel> get files => List.unmodifiable(_files);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  FileModel? get selectedFile => _selectedFile;
  bool get hasFiles => _files.isNotEmpty;

  /// Importe un nouveau fichier
  Future<FileModel?> importFile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final file = await fileImportService.importFile();

      if (file != null) {
        // Vérification des doublons
        final isDuplicate = _files.any(
          (f) => f.name == file.name && f.size == file.size,
        );

        if (isDuplicate) {
          _errorMessage = 'Ce fichier existe déjà';
          notifyListeners();
          return null;
        }

        // Ajout du fichier
        _files.insert(
          0,
          file,
        ); // Insertion au début pour avoir les plus récents en premier
        _selectedFile = file;

        // Limitation du nombre de fichiers en cache (par exemple 50)
        if (_files.length > 50) {
          _files = _files.sublist(0, 50);
        }

        notifyListeners();
        return file;
      }

      return null;
    } on FileException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      rethrow;
    } catch (e) {
      _errorMessage = 'Erreur inattendue: ${e.toString()}';
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Supprime un fichier par son ID et le place dans la corbeille
  void deleteFile(String id) {
    final file = getFileById(id);
    if (file != null) {
      // Déplacer le fichier vers la corbeille
      trashProvider.moveToTrash(file);

      // Supprimer de la liste actuelle
      _files.removeWhere((file) => file.id == id);

      // Si le fichier supprimé était sélectionné, le désélectionner
      if (_selectedFile?.id == id) {
        _selectedFile = null;
      }

      notifyListeners();
    }
  }

  /// Supprime plusieurs fichiers et les place dans la corbeille
  void deleteMultipleFiles(List<String> ids) {
    final filesToDelete = _files
        .where((file) => ids.contains(file.id))
        .toList();

    // Déplacer tous les fichiers vers la corbeille
    for (final file in filesToDelete) {
      trashProvider.moveToTrash(file);
    }

    // Supprimer de la liste actuelle
    _files.removeWhere((file) => ids.contains(file.id));

    if (_selectedFile != null && ids.contains(_selectedFile!.id)) {
      _selectedFile = null;
    }

    notifyListeners();
  }

  /// Supprime tous les fichiers et les place dans la corbeille
  void deleteAllFiles() {
    // Déplacer tous les fichiers vers la corbeille
    for (final file in _files) {
      trashProvider.moveToTrash(file);
    }

    _files.clear();
    _selectedFile = null;
    notifyListeners();
  }

  /// Sélectionne un fichier
  void selectFile(FileModel file) {
    _selectedFile = file;
    notifyListeners();
  }

  /// Désélectionne le fichier courant
  void deselectFile() {
    _selectedFile = null;
    notifyListeners();
  }

  /// Exporte un fichier
  Future<void> exportFile(String content, String fileName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await exportFileUseCase.execute(content, fileName);
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'export: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Recherche des fichiers par nom
  List<FileModel> searchFiles(String query) {
    if (query.isEmpty) return _files;

    final lowerQuery = query.toLowerCase();
    return _files
        .where((file) => file.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Filtre les fichiers par type
  List<FileModel> filterByType(FileType type) {
    return _files.where((file) => file.type == type).toList();
  }

  /// Trie les fichiers par nom
  void sortByName({bool ascending = true}) {
    _files.sort(
      (a, b) => ascending ? a.name.compareTo(b.name) : b.name.compareTo(a.name),
    );
    notifyListeners();
  }

  /// Trie les fichiers par date
  void sortByDate({bool ascending = true}) {
    _files.sort(
      (a, b) => ascending
          ? a.lastModified.compareTo(b.lastModified)
          : b.lastModified.compareTo(a.lastModified),
    );
    notifyListeners();
  }

  /// Trie les fichiers par taille
  void sortBySize({bool ascending = true}) {
    _files.sort(
      (a, b) => ascending ? a.size.compareTo(b.size) : b.size.compareTo(a.size),
    );
    notifyListeners();
  }

  /// Obtient le fichier par son ID
  FileModel? getFileById(String id) {
    try {
      return _files.firstWhere((file) => file.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Met à jour le contenu d'un fichier
  void updateFileContent(String id, String newContent) {
    final index = _files.indexWhere((file) => file.id == id);
    if (index != -1) {
      final updatedFile = FileModel(
        id: _files[index].id,
        name: _files[index].name,
        path: _files[index].path,
        size: newContent.length,
        lastModified: DateTime.now(),
        content: newContent,
        type: _files[index].type,
      );
      _files[index] = updatedFile;

      // Mise à jour du fichier sélectionné si nécessaire
      if (_selectedFile?.id == id) {
        _selectedFile = updatedFile;
      }

      notifyListeners();
    }
  }

  /// Efface le message d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Charge les fichiers récents au démarrage
  Future<void> _loadRecentFiles() async {
    try {
      // Cette fonctionnalité pourrait charger les fichiers depuis le stockage local
      // Pour l'instant, on garde une liste vide au démarrage
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des fichiers récents';
    }
  }

  /// Ajoute un fichier à la liste (pour la restauration depuis la corbeille ou création)
  void addFile(FileModel file) {
    // Vérifier si le fichier existe déjà
    final existingIndex = _files.indexWhere((f) => f.id == file.id);

    if (existingIndex == -1) {
      // Ajouter au début de la liste
      _files.insert(0, file);
      _selectedFile = file;
      notifyListeners(); // ← TRÈS IMPORTANT : notifier les écouteurs
    }
  }

  /// Rafraîchit la liste des fichiers
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();

    await _loadRecentFiles();

    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    // Nettoyage si nécessaire
    super.dispose();
  }
}
