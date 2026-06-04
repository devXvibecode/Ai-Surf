import 'dart:convert';
import 'package:dio/dio.dart';
import '../ai_provider.dart';
import '../models/chat_model.dart';

class NvidiaNimProvider implements AiProvider {
  final Dio _dio;
  final String apiKey;
  final String model;

  NvidiaNimProvider({
    required this.apiKey,
    this.model = 'nvidia/nemotron-3-super-120b-a12b',
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  String get name => 'NVIDIA NIM';

  @override
  Future<String> complete({
    required String prompt,
    List<ChatMessage>? history,
  }) async {
    final messages = _buildMessages(prompt, history);
    final response = await _dio.post(
      'https://integrate.api.nvidia.com/v1/chat/completions',
      options: Options(headers: _headers),
      data: {
        'model': model,
        'messages': messages,
        'stream': false,
        'max_tokens': 2048,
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
      'https://integrate.api.nvidia.com/v1/chat/completions',
      options: Options(
        headers: _headers,
        responseDecoder: (data, _, __) => String.fromCharCodes(data),
      ),
      data: {
        'model': model,
        'messages': messages,
        'stream': true,
        'max_tokens': 2048,
      },
    );

    final lines = (response.data as String).split('\n');
    for (final line in lines) {
      if (line.startsWith('data: ')) {
        final jsonStr = line.substring(6).trim();
        if (jsonStr == '[DONE]') break;
        try {
          final json = jsonDecode(jsonStr);
          final choices = json['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            final delta = choices[0]['delta'] as Map<String, dynamic>?;
            if (delta != null && delta['content'] != null) {
              yield delta['content'] as String;
            }
          }
        } catch (_) {}
      }
    }
  }

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      };

  List<Map<String, Object?>> _buildMessages(
    String prompt,
    List<ChatMessage>? history,
  ) {
    final messages = <Map<String, Object?>>[];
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
