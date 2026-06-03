import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/ai/ai_service.dart';
import '../../../core/ai/models/chat_model.dart';
import '../../../core/storage/hive_store.dart';

class ChatRepository {
  final AiService _aiService;
  final HiveStore _store;
  final _uuid = const Uuid();

  ChatRepository({
    required AiService aiService,
    required HiveStore store,
  })  : _aiService = aiService,
        _store = store;

  List<Conversation> loadConversations() {
    final data = _store.getConversations();
    return data.map((json) => _conversationFromJson(json)).toList();
  }

  void saveConversations(List<Conversation> conversations) {
    _store.saveConversations(
      conversations.map((c) => _conversationToJson(c)).toList(),
    );
  }

  Conversation createConversation() {
    final now = DateTime.now();
    return Conversation(
      id: _uuid.v4(),
      title: 'New Chat',
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<ChatMessage> sendMessage({
    required Conversation conversation,
    required String content,
  }) async {
    final userMessage = ChatMessage(
      id: _uuid.v4(),
      conversationId: conversation.id,
      role: MessageRole.user,
      content: content,
      createdAt: DateTime.now(),
    );

    return userMessage;
  }

  Stream<String> streamResponse({
    required Conversation conversation,
    required String prompt,
  }) {
    return _aiService.completeStream(
      prompt: prompt,
      history: conversation.messages,
    );
  }

  ChatMessage createAssistantMessage({
    required String conversationId,
    required String content,
  }) {
    return ChatMessage(
      id: _uuid.v4(),
      conversationId: conversationId,
      role: MessageRole.assistant,
      content: content,
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> _conversationToJson(Conversation c) {
    return {
      'id': c.id,
      'title': c.title,
      'messages': c.messages
          .map((m) => {
                'id': m.id,
                'conversationId': m.conversationId,
                'role': m.role.name,
                'content': m.content,
                'createdAt': m.createdAt.toIso8601String(),
              })
          .toList(),
      'createdAt': c.createdAt.toIso8601String(),
      'updatedAt': c.updatedAt.toIso8601String(),
    };
  }

  Conversation _conversationFromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'New Chat',
      messages: (json['messages'] as List? ?? [])
          .map((m) => ChatMessage(
                id: m['id'] as String,
                conversationId: m['conversationId'] as String,
                role: MessageRole.values.firstWhere(
                  (e) => e.name == m['role'],
                ),
                content: m['content'] as String,
                createdAt: DateTime.parse(m['createdAt'] as String),
              ))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    aiService: ref.watch(aiServiceProvider),
    store: ref.watch(hiveStoreProvider),
  );
});
