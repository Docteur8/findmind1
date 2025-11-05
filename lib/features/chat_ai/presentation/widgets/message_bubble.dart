//lib/features/chat_ai/presentation/widgets/message_bubble.dart
import 'package:flutter/material.dart';
import '../../../../data/models/message_model.dart';
import '../../../../core/theme/color_palette.dart';
import '../../../../core/utils/date_utils.dart';

/// Widget pour afficher une bulle de message
class MessageBubble extends StatefulWidget {
  final MessageModel message;
  final VoidCallback? onLongPress;

  const MessageBubble({super.key, required this.message, this.onLongPress});

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Animation d'apparition
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUser = widget.message.sender == MessageSender.user;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: isUser
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar pour l'IA
            if (!isUser) ...[_buildAvatar(isUser), const SizedBox(width: 8)],

            // Bulle de message
            Flexible(
              child: GestureDetector(
                onLongPress: widget.onLongPress,
                child: Column(
                  crossAxisAlignment: isUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _getBubbleColor(isUser),
                        borderRadius: _getBorderRadius(isUser),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Contenu du message
                          Text(
                            widget.message.content,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: _getTextColor(isUser)),
                          ),

                          // Timestamp
                          const SizedBox(height: 4),
                          Text(
                            AppDateUtils.formatTime(widget.message.timestamp),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: _getTextColor(isUser).withOpacity(0.6),
                                  fontSize: 11,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Espacement pour l'utilisateur
            if (isUser) const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  /// Construit l'avatar
  Widget _buildAvatar(bool isUser) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: isUser ? ColorPalette.primary : ColorPalette.secondary,
      child: isUser
          ? const Icon(Icons.person, color: Colors.white, size: 20)
          : const Text(
              'FM',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
    );
  }

  /// Obtient la couleur de la bulle
  Color _getBubbleColor(bool isUser) {
    if (isUser) {
      return ColorPalette.userMessage;
    }
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey.shade800
        : ColorPalette.aiMessage;
  }

  /// Obtient la couleur du texte
  Color _getTextColor(bool isUser) {
    if (isUser) return Colors.white;
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black87;
  }

  /// Obtient le rayon de bordure
  BorderRadius _getBorderRadius(bool isUser) {
    return BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(isUser ? 16 : 4),
      bottomRight: Radius.circular(isUser ? 4 : 16),
    );
  }
}
