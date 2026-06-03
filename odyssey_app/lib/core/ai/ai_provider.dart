import 'models/chat_model.dart';

abstract class AiProvider {
  String get name;
  Future<String> complete({
    required String prompt,
    List<ChatMessage>? history,
  });
  Stream<String> completeStream({
    required String prompt,
    List<ChatMessage>? history,
  });
}

enum AiProviderType { server, openai, anthropic, nvidia, local }

extension AiProviderTypeX on AiProviderType {
  String get displayName {
    return switch (this) {
      AiProviderType.server => 'Server (FastAPI)',
      AiProviderType.openai => 'OpenAI',
      AiProviderType.anthropic => 'Anthropic',
      AiProviderType.nvidia => 'NVIDIA NIM',
      AiProviderType.local => 'Local Model',
    };
  }
}

class NvidiaModel {
  final String id;
  final String label;
  const NvidiaModel(this.id, this.label);

  static const List<NvidiaModel> supported = [
    NvidiaModel('nvidia/nemotron-3-super-120b-a12b', 'Nemotron-3 Super 120B'),
    NvidiaModel('meta/llama-3.3-70b-instruct', 'Llama 3.3 70B'),
    NvidiaModel('mistralai/mistral-small-4-119b', 'Mistral Small 4 119B'),
    NvidiaModel('deepseek-ai/deepseek-r1', 'DeepSeek R1'),
  ];

  static NvidiaModel fromId(String id) {
    return supported.firstWhere(
      (m) => m.id == id,
      orElse: () => supported.first,
    );
  }
}
