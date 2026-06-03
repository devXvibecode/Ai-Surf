import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ai_provider.dart';
import 'providers/openai_provider.dart';
import 'providers/nvidia_provider.dart';
import '../settings/settings_provider.dart';
import 'models/chat_model.dart';

class AiService {
  AiProvider? _directProvider;

  final String serverUrl;
  final AiProviderType providerType;
  final String? apiKey;
  final String? nvidiaModel;

  AiService({
    required this.serverUrl,
    required this.providerType,
    this.apiKey,
    this.nvidiaModel,
  });

  AiProvider? get _provider {
    if (_directProvider != null) return _directProvider;
    switch (providerType) {
      case AiProviderType.openai:
        if (apiKey != null) {
          _directProvider = OpenAiProvider(apiKey: apiKey!);
          return _directProvider;
        }
        return null;
      case AiProviderType.nvidia:
        if (apiKey != null) {
          _directProvider = NvidiaNimProvider(
            apiKey: apiKey!,
            model: nvidiaModel ?? 'nvidia/nemotron-3-super-120b-a12b',
          );
          return _directProvider;
        }
        return null;
      case AiProviderType.server:
        return null; // Will use REST API
      case AiProviderType.anthropic:
      case AiProviderType.local:
        return null;
    }
  }

  Future<String> complete({
    required String prompt,
    List<ChatMessage>? history,
  }) async {
    final p = _provider;
    if (p != null) {
      return p.complete(prompt: prompt, history: history);
    }
    throw UnimplementedError('Server-based completion not yet implemented');
  }

  Stream<String> completeStream({
    required String prompt,
    List<ChatMessage>? history,
  }) async* {
    final p = _provider;
    if (p != null) {
      yield* p.completeStream(prompt: prompt, history: history);
      return;
    }
    throw UnimplementedError('Server-based streaming not yet implemented');
  }
}

final aiServiceProvider = Provider<AiService>((ref) {
  final settings = ref.watch(settingsProvider);
  return AiService(
    serverUrl: settings.serverUrl,
    providerType: settings.aiProvider,
    apiKey: settings.activeKey,
    nvidiaModel: settings.nvidiaModel,
  );
});
