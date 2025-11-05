//lib/domain/usecases/organize_content_usecase.dart
import '../interfaces/ai_repository_interface.dart';
import '../../data/models/ai_response_model.dart';
import '../../core/errors/app_exception.dart';

/// Use case pour réorganiser le contenu d'un fichier
class OrganizeContentUseCase {
  final AiRepositoryInterface repository;

  OrganizeContentUseCase({required this.repository});

  /// Exécute la réorganisation du contenu
  ///
  /// [content] Le contenu à réorganiser
  /// [model] Le modèle IA à utiliser
  /// [organizationType] Type d'organisation (optionnel)
  Future<AiResponseModel> execute(
    String content,
    String model, {
    OrganizationType? organizationType,
  }) async {
    // Validation du contenu
    if (content.trim().isEmpty) {
      throw AppException('Le contenu à réorganiser est vide');
    }

    // Vérification de la longueur minimale
    if (content.length < 50) {
      throw AppException('Le contenu est trop court pour être réorganisé');
    }

    try {
      return await repository.organizeContent(
        content,
        model,
        organizationType: organizationType?.description,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de la réorganisation: ${e.toString()}');
    }
  }

  /// Réorganise avec un type spécifique
  Future<AiResponseModel> executeWithType(
    String content,
    String model,
    OrganizationType type,
  ) async {
    if (content.trim().isEmpty) {
      throw AppException('Le contenu à réorganiser est vide');
    }

    try {
      return await repository.organizeContent(
        content,
        model,
        organizationType: type.description,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de la réorganisation: ${e.toString()}');
    }
  }
}

/// Types d'organisation disponibles
enum OrganizationType {
  chronological('ordre chronologique'),
  byTopic('par thème ou sujet'),
  byImportance('par ordre d\'importance'),
  hierarchical('hiérarchique avec sections et sous-sections'),
  alphabetical('ordre alphabétique'),
  logical('ordre logique progressif');

  final String description;

  const OrganizationType(this.description);
}
