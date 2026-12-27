import 'programming_courses.dart';

class TutorMessage {
  const TutorMessage({required this.role, required this.content});

  final String role;
  final String content;

  Map<String, String> toJson() => {'role': role, 'content': content};

  factory TutorMessage.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid chat message.');
    }
    final role = value['role'];
    final content = value['content'];
    if ((role != 'assistant' && role != 'user') || content is! String) {
      throw const FormatException('Invalid chat message fields.');
    }
    return TutorMessage(role: role as String, content: content);
  }
}

class AiChatConversation {
  const AiChatConversation({
    required this.id,
    required this.title,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String title;
  final ProgrammingLanguage language;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TutorMessage> messages;

  AiChatConversation copyWith({
    String? title,
    ProgrammingLanguage? language,
    DateTime? updatedAt,
    List<TutorMessage>? messages,
  }) {
    return AiChatConversation(
      id: id,
      title: title ?? this.title,
      language: language ?? this.language,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'language': language.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'messages': messages.map((message) => message.toJson()).toList(),
  };

  factory AiChatConversation.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid chat conversation.');
    }
    final id = value['id'];
    final title = value['title'];
    final languageName = value['language'];
    final createdAt = value['createdAt'];
    final updatedAt = value['updatedAt'];
    final rawMessages = value['messages'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        languageName is! String ||
        createdAt is! String ||
        updatedAt is! String ||
        rawMessages is! List) {
      throw const FormatException('Invalid chat conversation fields.');
    }
    final parsedCreatedAt = DateTime.tryParse(createdAt);
    final parsedUpdatedAt = DateTime.tryParse(updatedAt);
    ProgrammingLanguage? language;
    for (final value in ProgrammingLanguage.values) {
      if (value.name == languageName) {
        language = value;
        break;
      }
    }
    if (parsedCreatedAt == null || parsedUpdatedAt == null) {
      throw const FormatException('Invalid chat conversation timestamps.');
    }
    if (language == null) {
      throw const FormatException('Invalid chat conversation language.');
    }
    return AiChatConversation(
      id: id,
      title: title,
      language: language,
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      messages: rawMessages.map(TutorMessage.fromJson).toList(),
    );
  }
}
