import 'dart:convert';
import 'package:dio/dio.dart';
import '../ai_provider.dart';
import '../models/chat_model.dart';

class OpenAiProvider implements AiProvider {
  final Dio _dio;
  final String apiKey;
  final String model;

  OpenAiProvider({
    required this.apiKey,
    this.model = 'gpt-4o-mini',
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  String get name => 'OpenAI';

  @override
  Future<String> complete({
    required String prompt,
    List<ChatMessage>? history,
  }) async {
    final messages = _buildMessages(prompt, history);
    final response = await _dio.post(
      'https://api.openai.com/v1/chat/completions',
      options: Options(headers: _headers),
      data: {
        'model': model,
        'messages': messages,
        'stream': false,
      },
    );
    return response.data['choices'][0]['message']['content'] as String;
  }

  @override
  Stream<String> completeStream({
    required String prompt,
    List<ChatMessage>? history,
  }) async* {
    final messages = _buildMessages(prompt, history);
    final response = await _dio.post(
      'https://api.openai.com/v1/chat/completions',
      options: Options(
        headers: _headers,
        responseDecoder: (data, _, __) => String.fromCharCodes(data),
      ),
      data: {
        'model': model,
        'messages': messages,
        'stream': true,
        'stream_options': {'include_usage': false},
      },
    );

    final lines = (response.data as String).split('\n');
    for (final line in lines) {
      if (line.startsWith('data: ')) {
        final jsonStr = line.substring(6).trim();
        if (jsonStr == '[DONE]') break;
        try {
          final json = jsonDecode(jsonStr);
          final delta = json['choices'][0]['delta'];
          if (delta != null && delta['content'] != null) {
            yield delta['content'] as String;
          }
        } catch (_) {}
      }
    }
  }

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      };

  List<Map<String, String>> _buildMessages(
    String prompt,
    List<ChatMessage>? history,
  ) {
    final messages = <Map<String, String>>[];
    if (history != null) {
      for (final msg in history) {
        messages.add({
          'role': msg.role.name,
          'content': msg.content,
        });
      }
    }
    messages.add({'role': 'user', 'content': prompt});
    return messages;
  }
}
