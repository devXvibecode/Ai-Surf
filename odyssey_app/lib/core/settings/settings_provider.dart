import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ai/ai_provider.dart';
import '../storage/hive_store.dart';

class AppSettings {
  final String serverUrl;
  final AiProviderType aiProvider;
  final String? openAiKey;
  final String? anthropicKey;
  final String? nvidiaKey;
  final String nvidiaModel;
  final bool darkMode;

  const AppSettings({
    this.serverUrl = 'http://localhost:8000',
    this.aiProvider = AiProviderType.nvidia,
    this.openAiKey,
    this.anthropicKey,
    this.nvidiaKey,
    this.nvidiaModel = 'nvidia/nemotron-3-super-120b-a12b',
    this.darkMode = false,
  });

  String? get activeKey {
    return switch (aiProvider) {
      AiProviderType.openai => openAiKey,
      AiProviderType.anthropic => anthropicKey,
      AiProviderType.nvidia => nvidiaKey,
      _ => null,
    };
  }

  AppSettings copyWith({
    String? serverUrl,
    AiProviderType? aiProvider,
    String? openAiKey,
    String? anthropicKey,
    String? nvidiaKey,
    String? nvidiaModel,
    bool? darkMode,
  }) {
    return AppSettings(
      serverUrl: serverUrl ?? this.serverUrl,
      aiProvider: aiProvider ?? this.aiProvider,
      openAiKey: openAiKey ?? this.openAiKey,
      anthropicKey: anthropicKey ?? this.anthropicKey,
      nvidiaKey: nvidiaKey ?? this.nvidiaKey,
      nvidiaModel: nvidiaModel ?? this.nvidiaModel,
      darkMode: darkMode ?? this.darkMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'serverUrl': serverUrl,
        'aiProvider': aiProvider.name,
        'openAiKey': openAiKey,
        'anthropicKey': anthropicKey,
        'nvidiaKey': nvidiaKey,
        'nvidiaModel': nvidiaModel,
        'darkMode': darkMode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      serverUrl: json['serverUrl'] as String? ?? 'http://localhost:8000',
      aiProvider: AiProviderType.values.firstWhere(
        (e) => e.name == json['aiProvider'],
        orElse: () => AiProviderType.nvidia,
      ),
      openAiKey: json['openAiKey'] as String?,
      anthropicKey: json['anthropicKey'] as String?,
      nvidiaKey: json['nvidiaKey'] as String?,
      nvidiaModel:
          json['nvidiaModel'] as String? ?? 'nvidia/nemotron-3-super-120b-a12b',
      darkMode: json['darkMode'] as bool? ?? false,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final store = ref.read(hiveStoreProvider);
    final saved = store.getSettings();
    if (saved.isNotEmpty) {
      return AppSettings.fromJson(saved);
    }
    return const AppSettings();
  }

  void update(AppSettings updated) {
    state = updated;
    _persist();
  }

  void _persist() {
    final store = ref.read(hiveStoreProvider);
    store.saveSettings(state.toJson());
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
