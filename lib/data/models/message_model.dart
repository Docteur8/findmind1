//lib/data/models/message_model.dart
class MessageModel {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isTyping;
  final String? fileId;

  MessageModel({
    required this.id,
    required this.content,
    required this.sender,
    required this.timestamp,
    this.isTyping = false,
    this.fileId,
  });

  factory MessageModel.user(String content, {String? fileId}) {
    return MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
      fileId: fileId,
    );
  }

  factory MessageModel.ai(String content) {
    return MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
    );
  }

  factory MessageModel.typing() {
    return MessageModel(
      id: 'typing_${DateTime.now().millisecondsSinceEpoch}',
      content: '',
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      isTyping: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': sender.toString(),
      'timestamp': timestamp.toIso8601String(),
      'isTyping': isTyping,
      'fileId': fileId,
    };
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      content: json['content'],
      sender: MessageSender.values.firstWhere(
        (e) => e.toString() == json['sender'],
      ),
      timestamp: DateTime.parse(json['timestamp']),
      isTyping: json['isTyping'] ?? false,
      fileId: json['fileId'],
    );
  }
}

enum MessageSender { user, ai }
