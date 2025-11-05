//lib/data/models/ai_response_model.dart
class AiResponseModel {
  final String id;
  final String content;
  final String model;
  final int tokensUsed;
  final DateTime timestamp;

  AiResponseModel({
    required this.id,
    required this.content,
    required this.model,
    required this.tokensUsed,
    required this.timestamp,
  });

  factory AiResponseModel.fromApiResponse(Map<String, dynamic> json) {
    final choices = json['choices'] as List;
    final message = choices.first['message'] as Map<String, dynamic>;

    return AiResponseModel(
      id: json['id'],
      content: message['content'] as String,
      model: json['model'] as String,
      tokensUsed: json['usage']?['total_tokens'] as int? ?? 0,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'model': model,
      'tokensUsed': tokensUsed,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
