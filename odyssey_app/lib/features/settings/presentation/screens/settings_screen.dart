import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/settings/settings_provider.dart';
import '../../../../core/ai/ai_provider.dart' show AiProviderType, AiProviderTypeX, NvidiaModel;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Server section
          _sectionHeader(theme, 'Connection'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Server URL', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'http://localhost:8000',
                    ),
                    controller: TextEditingController(text: settings.serverUrl),
                    onChanged: (value) {
                      ref.read(settingsProvider.notifier).update(
                            settings.copyWith(serverUrl: value),
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // AI Provider section
          _sectionHeader(theme, 'AI Provider'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<AiProviderType>(
                    value: settings.aiProvider,
                    decoration: const InputDecoration(
                      labelText: 'Provider',
                    ),
                    items: AiProviderType.values
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.displayName),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(settingsProvider.notifier).update(
                              settings.copyWith(aiProvider: value),
                            );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (settings.aiProvider == AiProviderType.openai) ...[
                    Text('OpenAI API Key', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'sk-...',
                      ),
                      obscureText: true,
                      controller: TextEditingController(
                          text: settings.openAiKey ?? ''),
                      onChanged: (value) {
                        ref.read(settingsProvider.notifier).update(
                              settings.copyWith(openAiKey: value),
                            );
                      },
                    ),
                  ],
                  if (settings.aiProvider == AiProviderType.anthropic) ...[
                    Text('Anthropic API Key',
                        style: theme.textTheme.labelMedium),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'sk-ant-...',
                      ),
                      obscureText: true,
                      controller: TextEditingController(
                          text: settings.anthropicKey ?? ''),
                      onChanged: (value) {
                        ref.read(settingsProvider.notifier).update(
                              settings.copyWith(anthropicKey: value),
                            );
                      },
                    ),
                  ],
                  if (settings.aiProvider == AiProviderType.nvidia) ...[
                    Text('NVIDIA API Key', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'nvapi-...',
                      ),
                      obscureText: true,
                      controller: TextEditingController(
                          text: settings.nvidiaKey ?? ''),
                      onChanged: (value) {
                        ref.read(settingsProvider.notifier).update(
                              settings.copyWith(nvidiaKey: value),
                            );
                      },
                    ),
                    const SizedBox(height: 16),
                    Text('Model', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: settings.nvidiaModel,
                      items: NvidiaModel.supported
                          .map((m) => DropdownMenuItem(
                                value: m.id,
                                child: Text(m.label, style: const TextStyle(fontSize: 14)),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          ref.read(settingsProvider.notifier).update(
                                settings.copyWith(nvidiaModel: value),
                              );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // About
          _sectionHeader(theme, 'About'),
          Card(
            child: ListTile(
              title: const Text('Odyssey Browser'),
              subtitle: const Text('Version 0.1.0-dev'),
              leading: Icon(
                Icons.explore,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
