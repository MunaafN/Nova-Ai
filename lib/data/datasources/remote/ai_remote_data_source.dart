import '../../../core/constants/constants.dart';
import '../../../core/network/api_client.dart';
import '../../models/message_model.dart';
import '../../../domain/entities/ai_provider_entity.dart';
import '../../../domain/entities/message_entity.dart';

abstract class AIRemoteDataSource {
  Future<MessageModel> sendMessage({
    required AIProviderEntity provider,
    required List<MessageEntity> history,
    required String conversationId,
  });

  Future<bool> testConnection(AIProviderEntity provider);
}

class AIRemoteDataSourceImpl implements AIRemoteDataSource {
  final ApiClient apiClient;

  AIRemoteDataSourceImpl(this.apiClient);

  @override
  Future<MessageModel> sendMessage({
    required AIProviderEntity provider,
    required List<MessageEntity> history,
    required String conversationId,
  }) async {
    final providerId = provider.id;

    if (providerId == AppConstants.providerGemini) {
      return _sendGeminiMessage(provider, history, conversationId);
    } else {
      // OpenAI, OpenRouter, and LM Studio share standard OpenAI completions format
      return _sendOpenAIMessage(provider, history, conversationId);
    }
  }

  Future<MessageModel> _sendOpenAIMessage(
    AIProviderEntity provider,
    List<MessageEntity> history,
    String conversationId,
  ) async {
    // 1. Build headers
    final Map<String, dynamic> headers = {'Content-Type': 'application/json'};
    if (provider.apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${provider.apiKey}';
    }

    // 2. Format Messages
    final formattedMessages = history
        .map((msg) => {'role': msg.role, 'content': msg.content})
        .toList();

    // 3. Build URL
    String url = provider.baseUrl;
    if (!url.endsWith('/chat/completions')) {
      if (url.endsWith('/')) {
        url = '${url}chat/completions';
      } else {
        url = '$url/chat/completions';
      }
    }

    // 4. Request Body
    final data = {
      'model': provider.model,
      'messages': formattedMessages,
      'temperature': 0.7,
    };

    // 5. Send POST
    final response = await apiClient.post(url, data: data, headers: headers);

    // 6. Parse response
    if (response.statusCode == 200) {
      final resData = response.data;
      final choices = resData['choices'] as List?;
      if (choices != null && choices.isNotEmpty) {
        final choice = choices.first;
        final messageContent = choice['message']?['content'] as String?;
        if (messageContent != null) {
          return MessageModel(
            id: DateTime.now().millisecondsSinceEpoch
                .toString(), // Temp ID updated later
            conversationId: conversationId,
            role: 'assistant',
            content: messageContent.trim(),
            createdAt: DateTime.now(),
          );
        }
      }
      throw Exception('Invalid response structure from provider');
    } else {
      throw Exception('Failed to send message: ${response.statusMessage}');
    }
  }

  Future<MessageModel> _sendGeminiMessage(
    AIProviderEntity provider,
    List<MessageEntity> history,
    String conversationId,
  ) async {
    // Gemini API: https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=API_KEY
    final apiKey = provider.apiKey;
    if (apiKey.isEmpty) {
      throw Exception('API Key is required for Gemini');
    }

    final String url =
        '${provider.baseUrl}/models/${provider.model}:generateContent';

    // Format messages for Gemini
    final contents = history.map((msg) {
      // Gemini expects 'user' or 'model' roles
      final role = msg.role == 'user' ? 'user' : 'model';
      return {
        'role': role,
        'parts': [
          {'text': msg.content},
        ],
      };
    }).toList();

    final data = {
      'contents': contents,
      'generationConfig': {'temperature': 0.7},
    };

    final response = await apiClient.post(
      url,
      data: data,
      queryParameters: {'key': apiKey},
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final resData = response.data;
      final candidates = resData['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final candidate = candidates.first;
        final content = candidate['content'];
        final parts = content?['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          final text = parts.first['text'] as String?;
          if (text != null) {
            return MessageModel(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              conversationId: conversationId,
              role: 'assistant',
              content: text.trim(),
              createdAt: DateTime.now(),
            );
          }
        }
      }
      throw Exception('Invalid response structure from Gemini');
    } else {
      throw Exception(
        'Failed to send message to Gemini: ${response.statusMessage}',
      );
    }
  }

  @override
  Future<bool> testConnection(AIProviderEntity provider) async {
    try {
      if (provider.id == AppConstants.providerGemini) {
        // Test Gemini with a dummy prompt
        final String url =
            '${provider.baseUrl}/models/${provider.model}:generateContent';
        final data = {
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': 'ping'},
              ],
            },
          ],
        };
        final response = await apiClient.post(
          url,
          data: data,
          queryParameters: {'key': provider.apiKey},
          headers: {'Content-Type': 'application/json'},
        );
        return response.statusCode == 200;
      } else {
        // Test OpenAI / OpenRouter / LM Studio
        final Map<String, dynamic> headers = {
          'Content-Type': 'application/json',
        };
        if (provider.apiKey.isNotEmpty) {
          headers['Authorization'] = 'Bearer ${provider.apiKey}';
        }

        String url = provider.baseUrl;
        if (!url.endsWith('/chat/completions')) {
          if (url.endsWith('/')) {
            url = '${url}chat/completions';
          } else {
            url = '$url/chat/completions';
          }
        }

        final data = {
          'model': provider.model,
          'messages': [
            {'role': 'user', 'content': 'ping'},
          ],
          'max_tokens': 5,
        };

        final response = await apiClient.post(
          url,
          data: data,
          headers: headers,
        );
        return response.statusCode == 200;
      }
    } catch (_) {
      return false;
    }
  }
}
