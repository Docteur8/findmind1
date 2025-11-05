// ========== extract_key_information_usecase.dart ==========
import '../interfaces/ai_repository_interface.dart';
import '../../data/models/ai_response_model.dart';
import '../../core/errors/app_exception.dart';

/// Use case pour extraire les informations clés d'un fichier
class ExtractKeyInformationUseCase {
  final AiRepositoryInterface repository;

  ExtractKeyInformationUseCase({required this.repository});

  /// Extrait les informations clés du contenu
  Future<AiResponseModel> execute(
    String content,
    String model, {
    List<String>? specificFields,
  }) async {
    if (content.trim().isEmpty) {
      throw AppException('Le contenu est vide');
    }

    try {
      return await repository.extractKeyInformation(
        content,
        model,
        specificFields: specificFields,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur lors de l\'extraction: ${e.toString()}');
    }
  }
}
