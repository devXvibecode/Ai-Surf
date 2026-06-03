import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/ai/models/chat_model.dart';
import '../../data/chat_repository.dart';

class ChatState {
  final Conversation conversation;
  final bool isLoading;
  final String? error;

  const ChatState({
    required this.conversation,
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    Conversation? conversation,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      conversation: conversation ?? this.conversation,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  StreamSubscription<String>? _streamSub;

  @override
  ChatState build() {
    final repo = ref.read(chatRepositoryProvider);
    final conv = repo.createConversation();
    return ChatState(conversation: conv);
  }

  void loadConversation(String id) {
    final repo = ref.read(chatRepositoryProvider);
    final conversations = repo.loadConversations();
    final conv = conversations.firstWhere(
      (c) => c.id == id,
      orElse: () => repo.createConversation(),
    );
    state = ChatState(conversation: conv);
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;
    final repo = ref.read(chatRepositoryProvider);

    // Add user message
    final userMsg = await repo.sendMessage(
      conversation: state.conversation,
      content: content.trim(),
    );

    final updatedConv = state.conversation.copyWith(
      messages: [...state.conversation.messages, userMsg],
      updatedAt: DateTime.now(),
    );

    state = ChatState(conversation: updatedConv, isLoading: true);

    // Update title from first message
    if (updatedConv.messages.length == 1) {
      final title = content.trim().length > 60
          ? '${content.trim().substring(0, 60)}...'
          : content.trim();
      state = state.copyWith(
        conversation: updatedConv.copyWith(title: title),
      );
    }

    // Stream AI response
    final buffer = StringBuffer();
    final assistantId = DateTime.now().millisecondsSinceEpoch.toString();

    _streamSub = repo
        .streamResponse(
          conversation: updatedConv,
          prompt: content.trim(),
        )
        .listen(
      (chunk) {
        buffer.write(chunk);
        final assistantMsg = ChatMessage(
          id: assistantId,
          conversationId: updatedConv.id,
          role: MessageRole.assistant,
          content: buffer.toString(),
          createdAt: DateTime.now(),
        );

        final msgs = [...updatedConv.messages, userMsg, assistantMsg];
        state = state.copyWith(
          conversation: updatedConv.copyWith(messages: msgs),
          isLoading: chunk.isEmpty,
        );
      },
      onError: (err) {
        state = state.copyWith(
          isLoading: false,
          error: err.toString(),
        );
      },
      onDone: () {
        state = state.copyWith(isLoading: false);
        _persistConversations();
      },
    );
  }

  void cancelResponse() {
    _streamSub?.cancel();
    _streamSub = null;
    state = state.copyWith(isLoading: false);
  }

  void _persistConversations() {
    final repo = ref.read(chatRepositoryProvider);
    final conversations = repo.loadConversations();
    final idx = conversations.indexWhere(
      (c) => c.id == state.conversation.id,
    );
    if (idx >= 0) {
      conversations[idx] = state.conversation;
    } else {
      conversations.insert(0, state.conversation);
    }
    repo.saveConversations(conversations);
  }

  @override
  void dispose() {
    _streamSub?.cancel();
    super.dispose();
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, ChatState>(ChatNotifier.new);
