import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/ai_chat.dart';

class AiChatStoreException implements Exception {
  const AiChatStoreException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalAiChatStore {
  const LocalAiChatStore();

  Future<List<AiChatConversation>> load(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_keyFor(userId));
    if (stored == null) return [];

    try {
      final decoded = jsonDecode(stored);
      if (decoded is! List) {
        throw const FormatException('Chat history must be a list.');
      }
      final chats = decoded.map(AiChatConversation.fromJson).toList();
      chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return chats;
    } on FormatException catch (error) {
      throw AiChatStoreException('Не удалось прочитать историю ИИ: $error');
    }
  }

  Future<void> save(String userId, AiChatConversation conversation) async {
    final chats = await load(userId);
    final existingIndex = chats.indexWhere(
      (chat) => chat.id == conversation.id,
    );
    if (existingIndex < 0) {
      chats.add(conversation);
    } else {
      chats[existingIndex] = conversation;
    }
    await _write(userId, chats);
  }

  Future<void> delete(String userId, String conversationId) async {
    final chats = await load(userId);
    chats.removeWhere((chat) => chat.id == conversationId);
    await _write(userId, chats);
  }

  Future<void> _write(
    String userId,
    List<AiChatConversation> conversations,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _keyFor(userId),
      jsonEncode(conversations.map((chat) => chat.toJson()).toList()),
    );
    if (!saved) {
      throw const AiChatStoreException('Не удалось сохранить историю ИИ.');
    }
  }

  String _keyFor(String userId) {
    final encodedUserId = base64Url.encode(utf8.encode(userId.trim()));
    return 'ai_chat_history_$encodedUserId';
  }
}
