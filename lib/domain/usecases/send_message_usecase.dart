//lib/domain/usecases/send_message_usecase.dart
import '../interfaces/ai_repository_interface.dart';
import '../../data/models/ai_response_model.dart';

class SendMessageUseCase {
  final AiRepositoryInterface repository;

  SendMessageUseCase({required this.repository});

  Future<AiResponseModel> execute({
    required String message,
    required String model,
    List<Map<String, String>>? conversationHistory,
  }) async {
    return repository.sendMessage(
      message: message,
      model: model,
      conversationHistory: conversationHistory,
    );
  }
}
