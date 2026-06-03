import 'package:flutter/material.dart';

class ChatInput extends StatefulWidget {
  final bool isLoading;
  final void Function(String text) onSend;
  final VoidCallback onCancel;

  const ChatInput({
    super.key,
    required this.isLoading,
    required this.onSend,
    required this.onCancel,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.dividerColor, width: 0.5),
        ),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 8,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 6,
              minLines: 1,
              textInputAction: TextInputAction.send,
              enabled: !widget.isLoading,
              onSubmitted: widget.isLoading ? null : (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'Ask anything...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: widget.isLoading
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                widget.isLoading ? Icons.stop : Icons.arrow_upward,
                color: theme.colorScheme.onPrimary,
                size: 20,
              ),
              onPressed: widget.isLoading
                  ? widget.onCancel
                  : _submit,
            ),
          ),
        ],
      ),
    );
  }
}
