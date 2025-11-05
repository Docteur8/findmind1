//lib/data/datasources/ai_api_datasource.dart
import 'api_client.dart';
import '../models/ai_response_model.dart';
import '../../core/constants/api_constants.dart';

/// Source de données pour l'API IA
class AiApiDataSource {
  final ApiClient apiClient;

  AiApiDataSource({required this.apiClient});

  /// Envoie un message à l'IA
  Future<AiResponseModel> sendMessage({
    required String message,
    required String model,
    List<Map<String, String>>? conversationHistory,
    int maxTokens = 2000,
    double temperature = 0.7,
  }) async {
    final messages = _buildMessages(message, conversationHistory);

    final body = _buildRequestBody(
      model: model,
      messages: messages,
      maxTokens: maxTokens,
      temperature: temperature,
    );

    final endpoint = _getEndpoint();
    final response = await apiClient.post(endpoint, body: body);

    return AiResponseModel.fromApiResponse(response);
  }

  /// Résume un contenu
  Future<AiResponseModel> summarizeContent(
    String content,
    String model, {
    int? maxLength,
    String language = 'français', // ✅ Corrigé
    int maxTokens = 2000,
    double temperature = 0.7,
  }) async {
    final lengthInstruction = maxLength != null
        ? 'Le résumé doit contenir environ $maxLength mots.' // ✅ Corrigé
        : 'Faites un résumé concis et pertinent.'; // ✅ Corrigé

    final prompt =
        '''
Résumez le contenu suivant en $language de manière claire et structurée. // ✅ Corrigé
$lengthInstruction

Contenu à résumer : // ✅ Corrigé
---
$content
---

Fournissez un résumé qui capture les points essentiels du contenu. // ✅ Corrigé
''';

    return sendMessage(message: prompt, model: model);
  }

  /// Résume un contenu avec format structuré
  Future<AiResponseModel> summarizeContentStructured(
    String content,
    String model, {
    bool includeKeyPoints = true,
    bool includeStatistics = false,
  }) async {
    final sections = <String>[];

    sections.add('1. Résumé général (3-5 phrases)');

    if (includeKeyPoints) {
      sections.add('2. Points clés (liste à puces des idées principales)');
    }

    if (includeStatistics) {
      sections.add('3. Statistiques et chiffres importants');
    }

    sections.add('${sections.length + 1}. Conclusion ou message principal');

    final prompt =
        '''
Analysez et résumez le contenu suivant selon cette structure :

${sections.join('\n')}

Contenu à analyser :
---
$content
---

Fournissez un résumé qui capture les points essentiels du contenu.
''';

    return sendMessage(
      message: prompt,
      model: model,
      // maxTokens: maxTokens,
      // temperature: temperature,
    );
  }

  /// Réorganise un contenu
  Future<AiResponseModel> organizeContent(
    String content,
    String model, {
    String? organizationType,
  }) async {
    final organizationInstruction = organizationType != null
        ? 'Organisez selon : $organizationType'
        : 'Organisez de manière logique et cohérente';

    final prompt =
        '''
Réorganisez et structurez le contenu suivant pour le rendre plus clair et plus facile à comprendre.
$organizationInstruction.

Contenu à réorganiser :
---
$content
---

Instructions :
1. Créez une structure logique avec des sections claires
2. Regroupez les informations similaires ensemble
3. Utilisez des titres et sous-titres appropriés
4. Améliorez la lisibilité tout en préservant toutes les informations importantes
5. Répondez uniquement avec le contenu réorganisé, sans commentaires additionnels
''';

    return sendMessage(message: prompt, model: model);
  }

  /// Extrait des informations clés
  Future<AiResponseModel> extractKeyInformation(
    String content,
    String model, {
    List<String>? specificFields,
  }) async {
    final fieldsInstruction =
        specificFields != null && specificFields.isNotEmpty
        ? 'Concentrez-vous particulièrement sur : ${specificFields.join(', ')}'
        : 'Identifiez tous les éléments importants';

    final prompt =
        '''
Extrayez les informations clés du contenu suivant.
$fieldsInstruction.

Contenu :
---
$content
---

Présentez les informations sous forme de liste structurée avec :
- Dates importantes
- Noms et entités
- Chiffres et statistiques
- Concepts principaux
- Actions ou décisions importantes
''';

    return sendMessage(message: prompt, model: model);
  }

  /// Traduit un contenu
  Future<AiResponseModel> translateContent(
    String content,
    String model, {
    required String targetLanguage,
    String sourceLanguage = 'auto',
  }) async {
    final sourceInfo = sourceLanguage == 'auto'
        ? 'Détectez automatiquement la langue source.'
        : 'Langue source : $sourceLanguage';

    final prompt =
        '''
Traduisez le texte suivant en $targetLanguage.
$sourceInfo

Texte à traduire :
---
$content
---

Instructions :
1. Conservez le ton et le style du texte original
2. Adaptez les expressions idiomatiques si nécessaire
3. Maintenez la mise en forme (paragraphes, listes, etc.)
4. Répondez uniquement avec la traduction, sans commentaires
''';

    return sendMessage(message: prompt, model: model);
  }

  /// Analyse le sentiment
  Future<AiResponseModel> analyzeSentiment(String content, String model) async {
    final prompt =
        '''
Analysez le sentiment et le ton du contenu suivant.

Contenu :
---
$content
---

Fournissez une analyse incluant :
1. Sentiment général (positif, négatif, neutre ou mixte)
2. Score de sentiment (sur une échelle de -5 à +5)
3. Émotions principales détectées
4. Ton général (formel, informel, professionnel, etc.)
5. Citations ou passages clés justifiant votre analyse
''';

    return sendMessage(message: prompt, model: model);
  }

  /// Génère des questions
  Future<AiResponseModel> generateQuestions(
    String content,
    String model, {
    int questionCount = 5,
  }) async {
    final prompt =
        '''
Générez $questionCount questions pertinentes basées sur le contenu suivant.

Contenu :
---
$content
---

Les questions doivent :
1. Couvrir les points principaux du contenu
2. Être claires et précises
3. Varier en difficulté (faciles, moyennes, difficiles)
4. Encourager la réflexion et la compréhension

Format de réponse :
Q1: [Question]
Q2: [Question]
...
''';

    return sendMessage(message: prompt, model: model);
  }

  /// Construit les messages selon le format du fournisseur
  List<Map<String, String>> _buildMessages(
    String message,
    List<Map<String, String>>? conversationHistory,
  ) {
    final messages = <Map<String, String>>[];

    // Message système
    messages.add({
      'role': 'system',
      'content':
          'Vous êtes FileMind, un assistant intelligent pour l\'analyse de fichiers. Répondez de manière utile.',
    });

    // Historique de conversation
    if (conversationHistory != null) {
      messages.addAll(conversationHistory);
    }

    // Message utilisateur
    messages.add({'role': 'user', 'content': message});

    return messages;
  }

  /// Construit le corps de la requête selon le fournisseur
  Map<String, dynamic> _buildRequestBody({
    required String model,
    required List<Map<String, String>> messages,
    required int maxTokens,
    required double temperature,
  }) {
    final baseBody = {
      'model': model,
      'messages': messages,
      'temperature': temperature,
      'max_tokens': maxTokens,
    };

    // Adaptations spécifiques par fournisseur
    switch (apiClient.provider) {
      case ApiConstants.anthropic:
        return {
          'model': model,
          'prompt': _formatAnthropicPrompt(messages),
          'max_tokens_to_sample': maxTokens,
          'temperature': temperature,
        };
      default:
        return baseBody;
    }
  }

  /// Formate le prompt pour Anthropic
  String _formatAnthropicPrompt(List<Map<String, String>> messages) {
    final buffer = StringBuffer();

    for (final message in messages) {
      final role = message['role'];
      final content = message['content'];

      if (role == 'system') {
        buffer.write('\n\nHuman: $content');
      } else if (role == 'user') {
        buffer.write('\n\nHuman: $content');
      } else if (role == 'assistant') {
        buffer.write('\n\nAssistant: $content');
      }
    }

    buffer.write('\n\nAssistant:');
    return buffer.toString();
  }

  /// Obtient l'endpoint approprié selon le fournisseur
  String _getEndpoint() {
    switch (apiClient.provider) {
      case ApiConstants.anthropic:
        return ApiConstants.messages;
      default:
        return ApiConstants.chatCompletions;
    }
  }
}
