//lib/features/chat_ai/providers/chat_provider.dart
import 'package:flutter/material.dart';
import '../../../data/models/file_model.dart';
import '../../../data/models/message_model.dart';
import '../../../domain/usecases/send_message_usecase.dart';
import '../../../domain/usecases/summarize_file_usecase.dart';
import '../../../domain/usecases/organize_content_usecase.dart';
import '../../../core/constants/app_constants.dart';

/// Provider pour la gestion du chat avec l'IA
class ChatProvider with ChangeNotifier {
  final SendMessageUseCase sendMessageUseCase;
  final SummarizeFileUseCase summarizeFileUseCase;
  final OrganizeContentUseCase organizeContentUseCase;

  ChatProvider({
    required this.sendMessageUseCase,
    required this.summarizeFileUseCase,
    required this.organizeContentUseCase,
  });

  // État du provider
  final List<MessageModel> _messages = [];
  FileModel? _currentFile;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<MessageModel> get messages => List.unmodifiable(_messages);
  FileModel? get currentFile => _currentFile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMessages => _messages.isNotEmpty;

  /// Définit le fichier courant pour le contexte du chat
  void setCurrentFile(FileModel file) {
    _currentFile = file;
    _addSystemMessage('Fichier chargé: ${file.name}');
    notifyListeners();
  }

  /// Envoie un message à l'IA
  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    // Nettoyage de l'erreur précédente
    _errorMessage = null;

    // Ajout du message utilisateur
    _addMessage(MessageModel.user(message, fileId: _currentFile?.id));

    // Ajout de l'indicateur de frappe
    _addMessage(MessageModel.typing());
    _isLoading = true;
    notifyListeners();

    try {
      // Construction du message avec contexte du fichier si disponible
      final contextualMessage = _buildContextualMessage(message);

      // Envoi du message à l'IA
      final response = await sendMessageUseCase.execute(
        message: contextualMessage,
        model: AppConstants.defaultAiModel,
        conversationHistory: _getConversationHistory(),
      );

      // Suppression de l'indicateur de frappe
      _removeTypingIndicator();

      // Ajout de la réponse de l'IA
      _addMessage(MessageModel.ai(response.content));
    } catch (e) {
      _removeTypingIndicator();
      _errorMessage = 'Erreur: ${e.toString()}';
      _addMessage(
        MessageModel.ai(
          'Désolé, une erreur s\'est produite. Veuillez réessayer.',
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Résume le fichier courant
  Future<void> summarizeFile() async {
    if (_currentFile == null) {
      _errorMessage = 'Aucun fichier sélectionné';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _addMessage(MessageModel.user('Résume ce fichier'));
    _addMessage(MessageModel.typing());
    _isLoading = true;
    notifyListeners();

    try {
      final response = await summarizeFileUseCase.execute(
        _currentFile!.content,
        AppConstants.defaultAiModel,
      );

      _removeTypingIndicator();
      _addMessage(MessageModel.ai(response.content));
    } catch (e) {
      _removeTypingIndicator();
      _errorMessage = 'Erreur lors du résumé: ${e.toString()}';
      _addMessage(
        MessageModel.ai(
          'Désolé, je n\'ai pas pu générer le résumé. Veuillez réessayer.',
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Réorganise le contenu du fichier courant
  Future<void> organizeContent() async {
    if (_currentFile == null) {
      _errorMessage = 'Aucun fichier sélectionné';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _addMessage(MessageModel.user('Réorganise ce contenu'));
    _addMessage(MessageModel.typing());
    _isLoading = true;
    notifyListeners();

    try {
      final response = await organizeContentUseCase.execute(
        _currentFile!.content,
        AppConstants.defaultAiModel,
      );

      _removeTypingIndicator();
      _addMessage(MessageModel.ai(response.content));
    } catch (e) {
      _removeTypingIndicator();
      _errorMessage = 'Erreur lors de la réorganisation: ${e.toString()}';
      _addMessage(
        MessageModel.ai(
          'Désolé, je n\'ai pas pu réorganiser le contenu. Veuillez réessayer.',
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Vide tous les messages de la conversation
  void clearMessages() {
    _messages.clear();
    _errorMessage = null;
    notifyListeners();
  }

  /// Supprime un message spécifique
  void deleteMessage(String messageId) {
    _messages.removeWhere((message) => message.id == messageId);
    notifyListeners();
  }

  /// Réinitialise le chat
  void resetChat() {
    _messages.clear();
    _currentFile = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  // ========== Méthodes privées ==========

  /// Ajoute un message à la liste
  void _addMessage(MessageModel message) {
    _messages.add(message);
    notifyListeners();
  }

  /// Ajoute un message système
  void _addSystemMessage(String content) {
    _addMessage(MessageModel.ai(content));
  }

  /// Supprime l'indicateur de frappe
  void _removeTypingIndicator() {
    _messages.removeWhere((message) => message.isTyping);
  }

  /// Construit un message avec contexte du fichier
  String _buildContextualMessage(String message) {
    if (_currentFile == null) return message;

    return '''
Contexte du fichier:
- Nom: ${_currentFile!.name}
- Type: ${_currentFile!.type.toString().split('.').last}
- Taille: ${_currentFile!.size} octets

Contenu du fichier:
${_currentFile!.content}

Question de l'utilisateur:
$message
''';
  }

  /// Récupère l'historique de conversation pour le contexte
  List<Map<String, String>> _getConversationHistory() {
    return _messages
        .where((message) => !message.isTyping)
        .map(
          (message) => {
            'role': message.sender == MessageSender.user ? 'user' : 'assistant',
            'content': message.content,
          },
        )
        .toList();
  }
}
