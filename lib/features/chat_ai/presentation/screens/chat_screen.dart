//lib/features/chat_ai/presentation/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/file_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/message_model.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/ai_typing_indicator.dart';
import '../../providers/chat_provider.dart';

/// Écran de chat avec l'IA
class ChatScreen extends StatefulWidget {
  final FileModel? file;

  const ChatScreen({super.key, this.file});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final _scrollController = ScrollController();
  bool _showScrollButton = false;

  @override
  void initState() {
    super.initState();

    // Configuration du fichier initial
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ChatProvider>();
      if (widget.file != null) {
        provider.setCurrentFile(widget.file!);
      }
    });

    // Écoute du scroll
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  /// Écoute les changements de scroll
  void _scrollListener() {
    if (_scrollController.hasClients) {
      final showButton = _scrollController.offset > 100;
      if (showButton != _showScrollButton) {
        setState(() {
          _showScrollButton = showButton;
        });
      }
    }
  }

  /// Fait défiler vers le bas
  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;

    if (animated) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: AppConstants.animationDuration,
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chat avec FileMind'),
            if (widget.file != null)
              Text(
                widget.file!.name,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
          ],
        ),
        actions: [
          // Menu d'actions IA
          if (widget.file != null)
            PopupMenuButton<AiAction>(
              icon: const Icon(Icons.auto_awesome),
              onSelected: (action) => _handleAiAction(action),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: AiAction.summarize,
                  child: Row(
                    children: [
                      Icon(Icons.summarize),
                      SizedBox(width: 8),
                      Text('Résumer'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: AiAction.organize,
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome_mosaic),
                      SizedBox(width: 8),
                      Text('Réorganiser'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: AiAction.extract,
                  child: Row(
                    children: [
                      Icon(Icons.key),
                      SizedBox(width: 8),
                      Text('Extraire infos clés'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: AiAction.questions,
                  child: Row(
                    children: [
                      Icon(Icons.question_answer),
                      SizedBox(width: 8),
                      Text('Générer questions'),
                    ],
                  ),
                ),
              ],
            ),

          // Menu contextuel
          PopupMenuButton<ChatMenuAction>(
            onSelected: (action) => _handleMenuAction(action),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: ChatMenuAction.clear,
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep),
                    SizedBox(width: 8),
                    Text('Effacer la conversation'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: ChatMenuAction.export,
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Exporter la conversation'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Zone de messages
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, provider, child) {
                final messages = provider.messages;

                // Auto-scroll quand un nouveau message arrive
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (messages.isNotEmpty) {
                    _scrollToBottom();
                  }
                });

                // État vide
                if (messages.isEmpty) {
                  return _buildEmptyState();
                }

                // Liste des messages
                return Stack(
                  children: [
                    ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];

                        // Indicateur de frappe
                        if (message.isTyping) {
                          return const AiTypingIndicator();
                        }

                        // Message normal
                        return MessageBubble(
                          message: message,
                          onLongPress: () =>
                              _showMessageOptions(message.id, message.content),
                        );
                      },
                    ),

                    // Bouton pour scroller vers le bas
                    if (_showScrollButton)
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: FloatingActionButton.small(
                          onPressed: () => _scrollToBottom(),
                          child: const Icon(Icons.arrow_downward),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),

          // Barre de saisie
          ChatInputBar(
            onSendMessage: _sendMessage,
            enabled: !context.watch<ChatProvider>().isLoading,
          ),
        ],
      ),
    );
  }

  // ========== Widgets ==========

  /// Construit l'état vide
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Commencez une conversation',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            widget.file != null
                ? 'Posez des questions sur votre fichier'
                : 'Importez un fichier pour commencer',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade500),
          ),
          if (widget.file != null) ...[
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              children: [
                _buildSuggestionChip('Résume ce fichier', Icons.summarize),
                _buildSuggestionChip('Quels sont les points clés ?', Icons.key),
                _buildSuggestionChip(
                  'Réorganise le contenu',
                  Icons.auto_awesome_mosaic,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Construit une suggestion de question
  Widget _buildSuggestionChip(String label, IconData icon) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: () => _sendMessage(label),
    );
  }

  // ========== Actions ==========

  /// Envoie un message
  void _sendMessage(String message) {
    if (message.trim().isEmpty) return;

    final provider = context.read<ChatProvider>();
    provider.sendMessage(message);
  }

  /// Gère les actions IA
  void _handleAiAction(AiAction action) {
    final provider = context.read<ChatProvider>();

    switch (action) {
      case AiAction.summarize:
        provider.summarizeFile();
        break;
      case AiAction.organize:
        provider.organizeContent();
        break;
      case AiAction.extract:
        _sendMessage('Extrais les informations clés de ce fichier');
        break;
      case AiAction.questions:
        _sendMessage('Génère 5 questions basées sur ce contenu');
        break;
    }
  }

  /// Gère les actions du menu
  void _handleMenuAction(ChatMenuAction action) {
    final provider = context.read<ChatProvider>();

    switch (action) {
      case ChatMenuAction.clear:
        _confirmClearChat(provider);
        break;
      case ChatMenuAction.export:
        _exportConversation();
        break;
    }
  }

  /// Affiche les options d'un message
  void _showMessageOptions(String messageId, String content) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copier'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: content));
                Navigator.pop(context);
                _showSnackBar('Message copié');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                context.read<ChatProvider>().deleteMessage(messageId);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Confirme l'effacement du chat
  void _confirmClearChat(ChatProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer la conversation'),
        content: const Text(
          'Voulez-vous vraiment effacer toute la conversation ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              provider.clearMessages();
              Navigator.pop(context);
              _showSnackBar('Conversation effacée');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
  }

  /// Exporte la conversation
  void _exportConversation() {
    final provider = context.read<ChatProvider>();
    final messages = provider.messages;

    if (messages.isEmpty) {
      _showSnackBar('Aucun message à exporter');
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('=== Conversation FileMind ===\n');

    for (var message in messages) {
      if (!message.isTyping) {
        final sender = message.sender == MessageSender.user
            ? 'Vous'
            : 'FileMind';
        buffer.writeln('[$sender]: ${message.content}\n');
      }
    }

    // Ici vous pouvez implémenter l'export réel
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    _showSnackBar('Conversation copiée dans le presse-papiers');
  }

  /// Affiche un snackbar
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}

/// Actions IA disponibles
enum AiAction { summarize, organize, extract, questions }

/// Actions du menu
enum ChatMenuAction { clear, export }
