import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Service responsible for interacting with the AI backend.  
///
/// The API key and model definition are no longer hard‑coded; instead they
/// are pulled from [AppConfig], which loads values from compile‑time
/// environment variables.  This prevents leaking secrets into source control
/// and allows different values to be supplied at build time.  See
/// `lib/config.dart` for details.
class AIService {
  /// Base URL for OpenRouter chat completions.
  static const _openRouterUrl =
      'https://openrouter.ai/api/v1/chat/completions';

  /// Base URL template for Google’s Gemini generative API.
  /// Note: the actual request URL is assembled at runtime based on the
  /// selected model and API key.
  static const _googleBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  /// Sends a prompt to the configured AI backend and returns the assistant's
  /// reply.  The backend provider is determined by
  /// [AppConfig.apiProvider].  Supported providers are `openrouter` and
  /// `google`.  When using Google’s Gemini API you must supply
  /// `GOOGLE_AI_API_KEY` and `GOOGLE_AI_MODEL` via Dart defines.  When
  /// using OpenRouter you must supply `OPEN_ROUTER_API_KEY` and optionally
  /// `OPEN_ROUTER_MODEL`.
  Future<String> sendMessage(String prompt) async {
    final provider = AppConfig.apiProvider.toLowerCase();

    switch (provider) {
      case 'google':
        return _sendGoogle(prompt);
      case 'openrouter':
      default:
        return _sendOpenRouter(prompt);
    }
  }

  /// Internal helper to send a prompt via OpenRouter.  Returns the
  /// assistant’s reply or a fallback message on failure.
  Future<String> _sendOpenRouter(String prompt) async {
    final apiKey = AppConfig.openRouterApiKey;
    final model = AppConfig.openRouterModel;

    if (apiKey.isEmpty) {
      return 'OpenRouter API key not configured. Please provide OPEN_ROUTER_API_KEY at build time.';
    }

    final response = await http.post(
      Uri.parse(_openRouterUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: json.encode({
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content': 'You are a helpful medical assistant.'
          },
          {
            'role': 'user',
            'content': prompt,
          }
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final content = data['choices']?[0]?['message']?['content'];
      return content?.toString() ?? '';
    } else {
      print('OpenRouter request failed: ${response.statusCode}');
      print(response.body);
      return "Sorry, I'm unable to respond right now.";
    }
  }

  /// Internal helper to send a prompt via Google’s Gemini API.  Returns the
  /// assistant’s reply or a fallback message on failure.
  Future<String> _sendGoogle(String prompt) async {
    final apiKey = AppConfig.googleAiApiKey;
    final model = AppConfig.googleAiModel;

    if (apiKey.isEmpty) {
      return 'Google AI API key not configured. Please provide GOOGLE_AI_API_KEY at build time.';
    }

    final url =
        '$_googleBaseUrl/$model:generateContent?key=$apiKey';

    final body = json.encode({
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt}
          ]
        }
      ]
    });

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      try {
        final data = json.decode(response.body);
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates.first['content'];
          if (content != null && content['parts'] is List) {
            final parts = content['parts'] as List;
            if (parts.isNotEmpty && parts.first['text'] != null) {
              return parts.first['text'].toString();
            }
          }
        }
      } catch (e) {
        print('Error parsing Google AI response: $e');
      }
      return '';
    } else {
      print('Google AI request failed: ${response.statusCode}');
      print(response.body);
      return "Sorry, I'm unable to respond right now.";
    }
  }
}
