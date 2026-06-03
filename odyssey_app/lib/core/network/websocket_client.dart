import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../settings/settings_provider.dart';

class WebSocketClient {
  WebSocketChannel? _channel;

  void connect({
    required String url,
    required void Function(String message) onMessage,
    void Function()? onDone,
    void Function(dynamic)? onError,
  }) {
    _channel = WebSocketChannel.connect(Uri.parse(url));
    _channel!.stream.listen(
      (data) => onMessage(data as String),
      onDone: onDone,
      onError: onError,
    );
  }

  void send(Map<String, dynamic> data) {
    _channel?.sink.add(jsonEncode(data));
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
}

final wsClientProvider = Provider<WebSocketClient>((ref) {
  return WebSocketClient();
});
