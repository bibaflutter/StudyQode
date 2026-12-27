import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/core/ai_chat.dart';
import 'package:app/core/programming_courses.dart';
import 'package:app/data/local_ai_chat_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists, updates, sorts, and deletes chats per learner', () async {
    const store = LocalAiChatStore();
    final first = _conversation(
      id: 'first',
      title: 'Переменные',
      updatedAt: DateTime.utc(2026, 1, 1),
    );
    final second = _conversation(
      id: 'second',
      title: 'Циклы',
      updatedAt: DateTime.utc(2026, 1, 2),
    );

    await store.save('learner-a', first);
    await store.save('learner-a', second);
    await store.save('learner-b', first);
    await store.save('Learner-A', second);

    expect((await store.load('learner-a')).map((chat) => chat.id), [
      'second',
      'first',
    ]);
    expect((await store.load('learner-b')).single.id, 'first');
    expect((await store.load('Learner-A')).single.id, 'second');
    expect(await store.load('learner-a'), isNotEmpty);

    final updated = first.copyWith(
      title: 'Изменённый заголовок',
      language: ProgrammingLanguage.java,
      updatedAt: DateTime.utc(2026, 1, 3),
      messages: const [
        TutorMessage(role: 'assistant', content: 'Привет'),
        TutorMessage(role: 'user', content: 'Расскажи о переменных'),
      ],
    );
    await store.save('learner-a', updated);

    final conversations = await store.load('learner-a');
    expect(conversations.first.title, 'Изменённый заголовок');
    expect(conversations.first.language, ProgrammingLanguage.java);
    expect(conversations.first.messages.last.content, 'Расскажи о переменных');

    await store.delete('learner-a', 'first');
    expect((await store.load('learner-a')).map((chat) => chat.id), ['second']);
  });

  test('returns an empty list for a learner without saved chats', () async {
    expect(await const LocalAiChatStore().load('new-learner'), isEmpty);
  });
}

AiChatConversation _conversation({
  required String id,
  required String title,
  required DateTime updatedAt,
}) {
  return AiChatConversation(
    id: id,
    title: title,
    language: ProgrammingLanguage.python,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: updatedAt,
    messages: const [TutorMessage(role: 'assistant', content: 'Привет')],
  );
}
