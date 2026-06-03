import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveStore {
  static const _conversationsBox = 'conversations';
  static const _settingsBox = 'settings';
  static const _memoryBox = 'memory';

  static Future<void> init() async {
    await Hive.openBox(_conversationsBox);
    await Hive.openBox(_settingsBox);
    await Hive.openBox(_memoryBox);
  }

  Box get _conversations => Hive.box(_conversationsBox);
  Box get _settings => Hive.box(_settingsBox);
  Box get _memory => Hive.box(_memoryBox);

  // Conversations
  List<Map<String, dynamic>> getConversations() {
    final data = _conversations.get('conversations') as List? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  void saveConversations(List<Map<String, dynamic>> conversations) {
    _conversations.put('conversations', conversations);
  }

  // Settings
  Map<String, dynamic> getSettings() {
    return Map.from(_settings.get('settings', defaultValue: {}));
  }

  void saveSettings(Map<String, dynamic> settings) {
    _settings.put('settings', settings);
  }

  // Memory
  List<Map<String, dynamic>> getMemory() {
    final data = _memory.get('memory') as List? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  void saveMemory(List<Map<String, dynamic>> entries) {
    _memory.put('memory', entries);
  }
}

final hiveStoreProvider = Provider<HiveStore>((ref) => HiveStore());
