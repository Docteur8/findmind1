// lib/data/datasources/api_client.dart
import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/errors/app_exception.dart';
import '../../core/constants/api_constants.dart';

/// Client HTTP universel compatible avec plusieurs fournisseurs IA
class ApiClient {
  final String baseUrl;
  final String apiKey;
  final String provider;
  final Duration timeout;

  ApiClient({
    required this.baseUrl,
    required this.apiKey,
    required this.provider,
    this.timeout = const Duration(seconds: 30),
  });

  /// Envoie une requête POST
Future<Map<String, dynamic>> post(
  String endpoint, {
  Map<String, dynamic>? body,
  Map<String, String>? additionalHeaders,
}) async {
  try {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = _buildHeaders(additionalHeaders);
    final adaptedBody = _adaptRequestBody(body);

    final response = await http
        .post(url, headers: headers, body: json.encode(adaptedBody))
        .timeout(
          timeout,
          onTimeout: () => throw TimeoutException('La requête a expiré'), // ✅ Corrigé
        );

    return _handleResponse(response);
  } on TimeoutException catch (e) {
    throw NetworkException('Délai dépassé: ${e.message}'); // ✅ Corrigé
  } on http.ClientException catch (e) {
    throw NetworkException('Erreur réseau: ${e.message}'); // ✅ Corrigé
  } on SocketException {
    throw NetworkException('Pas de connexion Internet'); // ✅ NOUVEAU
  } catch (e) {
    if (e is AppException) rethrow;
    throw AppException('Erreur inattendue: ${e.toString()}');
  }
}

  /// Envoie une requête GET
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParameters,
    Map<String, String>? additionalHeaders,
  }) async {
    try {
      var url = Uri.parse('$baseUrl$endpoint');
      if (queryParameters != null && queryParameters.isNotEmpty) {
        url = url.replace(queryParameters: queryParameters);
      }

      final headers = _buildHeaders(additionalHeaders);
      final response =
          await http.get(url, headers: headers).timeout(timeout, onTimeout: () {
        throw TimeoutException('La requête a expiré');
      });

      return _handleResponse(response);
    } on TimeoutException catch (e) {
      throw NetworkException('Délai dépassé: ${e.message}');
    } on http.ClientException catch (e) {
      throw NetworkException('Erreur réseau: ${e.message}');
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Erreur inattendue: ${e.toString()}');
    }
  }

  // ==================== MÉTHODES PRIVÉES ====================

  /// Construit les en-têtes de requête selon le fournisseur
  Map<String, String> _buildHeaders(Map<String, String>? additionalHeaders) {
    final headers = ApiConstants.getHeaders(provider, apiKey);
    if (additionalHeaders != null) headers.addAll(additionalHeaders);
    return headers;
  }

  /// Adapte le corps de la requête selon le fournisseur
  Map<String, dynamic>? _adaptRequestBody(Map<String, dynamic>? body) {
    if (body == null) return null;
    switch (provider) {
      case ApiConstants.anthropic:
        return _adaptAnthropicRequest(body);
      default:
        return body;
    }
  }

  /// Adaptation spécifique pour Anthropic
  Map<String, dynamic> _adaptAnthropicRequest(Map<String, dynamic> body) {
    final adapted = Map<String, dynamic>.from(body);

    // Conversion du format "messages" → "prompt"
    if (adapted.containsKey('messages')) {
      final messages = adapted['messages'] as List;
      final buffer = StringBuffer();
      for (final msg in messages) {
        final role = msg['role'];
        final content = msg['content'];
        buffer.writeln(role == 'user'
            ? '\n\nHuman: $content'
            : '\n\nAssistant: $content');
      }
      buffer.write('\n\nAssistant:');
      adapted
        ..remove('messages')
        ..addAll({
          'prompt': buffer.toString(),
          'max_tokens_to_sample': adapted['max_tokens'] ?? 2000,
        });
    }

    return adapted;
  }

  /// Analyse et adapte la réponse API selon le fournisseur
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {'success': true};

      try {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return _adaptResponseBody(decoded);
      } catch (_) {
        throw ApiException('Réponse JSON invalide', code: 'INVALID_JSON');
      }
    }

    // Gestion des erreurs HTTP
    final error = _extractErrorMessage(response);
    if (response.statusCode >= 400 && response.statusCode < 500) {
      switch (response.statusCode) {
        case 400:
          throw ApiException('Requête invalide: $error', code: 'BAD_REQUEST');
        case 401:
          throw ApiException('Clé API invalide', code: 'UNAUTHORIZED');
        case 403:
          throw ApiException('Accès interdit', code: 'FORBIDDEN');
        case 404:
          throw ApiException('Ressource non trouvée', code: 'NOT_FOUND');
        case 429:
          throw ApiException('Trop de requêtes', code: 'RATE_LIMIT');
        default:
          throw ApiException('Erreur client: $error', code: 'CLIENT_ERROR');
      }
    }

    if (response.statusCode >= 500) {
      throw ApiException('Erreur serveur: $error', code: 'SERVER_ERROR');
    }

    throw ApiException('Erreur HTTP ${response.statusCode}: $error');
  }

  /// Convertit la réponse d’un fournisseur externe au format standard
  Map<String, dynamic> _adaptResponseBody(Map<String, dynamic> body) {
    if (provider == ApiConstants.anthropic) {
      return {
        'id': 'anthropic-${DateTime.now().millisecondsSinceEpoch}',
        'object': 'chat.completion',
        'created': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'model': body['model'] ?? 'claude-3-sonnet',
        'choices': [
          {
            'index': 0,
            'message': {
              'role': 'assistant',
              'content': (body['completion'] ?? '').toString().trim(),
            },
            'finish_reason': 'stop'
          }
        ],
        'usage': {
          'prompt_tokens': 0,
          'completion_tokens': 0,
          'total_tokens': 0,
        },
      };
    }
    return body;
  }

  /// Extraction du message d’erreur JSON
  String _extractErrorMessage(http.Response response) {
    try {
      final decoded = json.decode(response.body);
      if (decoded is Map<String, dynamic>) {
        if (decoded.containsKey('error')) {
          final error = decoded['error'];
          if (error is String) return error;
          if (error is Map && error['message'] != null) {
            return error['message'].toString();
          }
        }
        if (decoded['message'] != null) return decoded['message'].toString();
      }
      return response.body;
    } catch (_) {
      return response.body.isNotEmpty ? response.body : 'Erreur inconnue';
    }
  }
}
