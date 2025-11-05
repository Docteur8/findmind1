//lib/data/models/trash_item_model.dart
import 'file_model.dart';

/// Modèle pour les éléments dans la corbeille
class TrashItemModel {
  final String id;
  final FileModel file;
  final DateTime deletedAt;
  final String deletedFrom; // Chemin d'origine

  TrashItemModel({
    required this.id,
    required this.file,
    required this.deletedAt,
    required this.deletedFrom,
  });

  /// Crée un élément de corbeille depuis un fichier
  factory TrashItemModel.fromFile(FileModel file, String deletedFrom) {
    return TrashItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      file: file,
      deletedAt: DateTime.now(),
      deletedFrom: deletedFrom,
    );
  }

  /// Convertit en JSON pour stockage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file': file.toJson(),
      'deletedAt': deletedAt.toIso8601String(),
      'deletedFrom': deletedFrom,
    };
  }

  /// Crée depuis JSON
  factory TrashItemModel.fromJson(Map<String, dynamic> json) {
    return TrashItemModel(
      id: json['id'],
      file: FileModel.fromJson(json['file']),
      deletedAt: DateTime.parse(json['deletedAt']),
      deletedFrom: json['deletedFrom'],
    );
  }

  /// Calcule les jours restants avant suppression définitive (30 jours)
  int get daysUntilPermanentDeletion {
    final now = DateTime.now();
    final expirationDate = deletedAt.add(const Duration(days: 30));
    final difference = expirationDate.difference(now);
    return difference.inDays > 0 ? difference.inDays : 0;
  }

  /// Vérifie si l'élément doit être supprimé définitivement
  bool get shouldBePermanentlyDeleted {
    return daysUntilPermanentDeletion <= 0;
  }
}