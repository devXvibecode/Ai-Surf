import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ai/models/chat_model.dart';
import '../../../../core/storage/hive_store.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 2),
              // Logo & tagline
              Row(
                children: [
                  Icon(
                    Icons.explore,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Odyssey',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'What would you like\nto accomplish?',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 48),
              // Quick action chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _suggestionChip(theme, '🔍  Research a topic'),
                  _suggestionChip(theme, '📊  Compare products'),
                  _suggestionChip(theme, '📝  Summarize article'),
                  _suggestionChip(theme, '💼  Find a job'),
                  _suggestionChip(theme, '✈️  Plan a trip'),
                ],
              ),
              const Spacer(flex: 2),
              // Recent conversations
              _RecentConversations(),
              const SizedBox(height: 24),
              // Start button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final repo = ref.read(chatRepositoryProvider);
                    final conv = repo.createConversation();
                    context.push('/chat/${conv.id}');
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Start a conversation',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _suggestionChip(ThemeData theme, String label) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 13)),
      onPressed: () {},
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _RecentConversations extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(hiveStoreProvider);
    final conversations = store.getConversations();
    final theme = Theme.of(context);

    if (conversations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...conversations.take(3).map(
              (conv) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.chat_outlined, size: 20),
                title: Text(
                  conv['title'] as String? ?? 'New Chat',
                  style: const TextStyle(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  context.push('/chat/${conv['id']}');
                },
              ),
            ),
      ],
    );
  }
}
