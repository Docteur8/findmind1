//lib/features/file_manager/providers/trash_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../data/models/file_model.dart';
import '../../../data/models/trash_item_model.dart';
import '../../../core/config/app_config.dart';

/// Provider pour la gestion de la corbeille
class TrashProvider with ChangeNotifier {
  // État
  List<TrashItemModel> _trashItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<TrashItemModel> get trashItems => List.unmodifiable(_trashItems);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasItems => _trashItems.isNotEmpty;
  int get itemCount => _trashItems.length;

  /// Constructeur - Charge les éléments au démarrage
  TrashProvider() {
    _loadTrashItems();
    _startAutoCleanup();
  }

  // ========== CHARGEMENT ET SAUVEGARDE ==========

  /// Charge les éléments de la corbeille depuis le stockage
  Future<void> _loadTrashItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      final jsonString = AppConfig.prefs.getString('trash_items');
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> jsonList = json.decode(jsonString);
        _trashItems = jsonList
            .map((json) => TrashItemModel.fromJson(json))
            .toList();
        
        // Nettoyer les éléments expirés automatiquement
        _cleanupExpiredItems();
      }
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement de la corbeille: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sauvegarde les éléments de la corbeille
  Future<void> _saveTrashItems() async {
    try {
      final jsonList = _trashItems.map((item) => item.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await AppConfig.prefs.setString('trash_items', jsonString);
    } catch (e) {
      _errorMessage = 'Erreur lors de la sauvegarde: $e';
      notifyListeners();
    }
  }

  // ========== GESTION DES ÉLÉMENTS ==========

  /// Ajoute un fichier à la corbeille
  Future<void> moveToTrash(FileModel file, {String deletedFrom = 'Files'}) async {
    try {
      final trashItem = TrashItemModel.fromFile(file, deletedFrom);
      _trashItems.insert(0, trashItem); // Ajouter en premier
      await _saveTrashItems();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors du déplacement vers la corbeille: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Restaure un fichier depuis la corbeille et le retourne
  FileModel? restoreFromTrash(String id) {
    try {
      final index = _trashItems.indexWhere((item) => item.id == id);
      if (index != -1) {
        final trashItem = _trashItems.removeAt(index);
        notifyListeners();
        return trashItem.file; // Retourne le fichier restauré
      }
      return null;
    } catch (e) {
      debugPrint('Erreur lors de la restauration: $e');
      return null;
    }
  }

  /// Supprime définitivement un élément
  Future<void> permanentlyDelete(String itemId) async {
    try {
      _trashItems.removeWhere((item) => item.id == itemId);
      await _saveTrashItems();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Vide complètement la corbeille
  Future<void> emptyTrash() async {
    try {
      _trashItems.clear();
      await _saveTrashItems();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors du vidage: $e';
      notifyListeners();
      rethrow;
    }
  }

  // ========== NETTOYAGE AUTOMATIQUE ==========

  /// Nettoie les éléments expirés (> 30 jours)
  void _cleanupExpiredItems() {
    final initialCount = _trashItems.length;
    _trashItems.removeWhere((item) => item.shouldBePermanentlyDeleted);
    
    if (_trashItems.length < initialCount) {
      _saveTrashItems();
      notifyListeners();
    }
  }

  /// Démarre le nettoyage automatique périodique
  void _startAutoCleanup() {
    // Nettoyer toutes les heures
    Future.delayed(const Duration(hours: 1), () {
      _cleanupExpiredItems();
      _startAutoCleanup(); // Récursif
    });
  }

  // ========== STATISTIQUES ==========

  /// Obtient le nombre d'éléments qui expirent bientôt (< 7 jours)
  int get itemsExpiringSoon {
    return _trashItems.where((item) => item.daysUntilPermanentDeletion <= 7).length;
  }

  /// Obtient la taille totale de la corbeille en bytes
  int get totalTrashSize {
    return _trashItems.fold(0, (sum, item) => sum + item.file.size);
  }

  /// Obtient les éléments triés par date de suppression (récent en premier)
  List<TrashItemModel> get itemsSortedByDate {
    final sorted = List<TrashItemModel>.from(_trashItems);
    sorted.sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
    return sorted;
  }

  /// Obtient les éléments triés par expiration (expire bientôt en premier)
  List<TrashItemModel> get itemsSortedByExpiration {
    final sorted = List<TrashItemModel>.from(_trashItems);
    sorted.sort((a, b) => 
      a.daysUntilPermanentDeletion.compareTo(b.daysUntilPermanentDeletion)
    );
    return sorted;
  }

  // ========== RECHERCHE ET FILTRAGE ==========

  /// Recherche des éléments par nom
  List<TrashItemModel> searchItems(String query) {
    if (query.isEmpty) return _trashItems;
    
    final lowerQuery = query.toLowerCase();
    return _trashItems.where((item) => 
      item.file.name.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  /// Filtre les éléments par type de fichier
  List<TrashItemModel> filterByType(FileType type) {
    return _trashItems.where((item) => item.file.type == type).toList();
  }

  /// Obtient un élément spécifique par ID
  TrashItemModel? getItemById(String itemId) {
    try {
      return _trashItems.firstWhere((item) => item.id == itemId);
    } catch (e) {
      return null;
    }
  }

  // ========== UTILITAIRES ==========

  /// Efface le message d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Rafraîchit la corbeille
  Future<void> refresh() async {
    await _loadTrashItems();
  }

  /// Restaure tous les éléments
  List<FileModel> restoreAll() {
    final restoredFiles = _trashItems.map((item) => item.file).toList();
    _trashItems.clear();
    _saveTrashItems();
    notifyListeners();
    return restoredFiles;
  }

  @override
  void dispose() {
    // Sauvegarder avant de disposer
    _saveTrashItems();
    super.dispose();
  }
}