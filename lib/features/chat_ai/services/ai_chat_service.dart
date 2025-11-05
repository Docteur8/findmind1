//lib/features/chat_ai/services/ai_chat_service.dart
import '../../../data/models/ai_response_model.dart';
import '../../../domain/usecases/send_message_usecase.dart';

class AiChatService {
  final SendMessageUseCase sendMessageUseCase;

  AiChatService({required this.sendMessageUseCase});

  Future<AiResponseModel> sendMessage({
    required String message,
    required String model,
    List<Map<String, String>>? history,
  }) async {
    return sendMessageUseCase.execute(
      message: message,
      model: model,
      conversationHistory: history,
    );
  }
}
