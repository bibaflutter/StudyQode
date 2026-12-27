import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:app/core/ai_chat.dart';
import 'package:app/core/programming_courses.dart';
import 'package:app/features/ai_tutor/ai_tutor_service.dart';

void main() {
  test(
    'checks that the configured model is installed in local Ollama',
    () async {
      final service = AiTutorService(
        endpoint: Uri.parse('http://10.0.2.2:11434/v1/chat/completions'),
        model: 'gemma3:1b',
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/tags');
          return http.Response(
            jsonEncode({
              'models': [
                {'name': 'gemma3:1b', 'model': 'gemma3:1b'},
              ],
            }),
            200,
          );
        }),
      );

      await expectLater(service.checkConnection(), completes);
    },
  );

  test('explains how to install the configured model', () async {
    final service = AiTutorService(
      endpoint: Uri.parse('http://10.0.2.2:11434/v1/chat/completions'),
      model: 'gemma3:1b',
      client: MockClient(
        (_) async => http.Response(jsonEncode({'models': []}), 200),
      ),
    );

    expect(
      service.checkConnection(),
      throwsA(
        isA<AiTutorException>().having(
          (error) => error.message,
          'message',
          contains('ollama pull gemma3:1b'),
        ),
      ),
    );
  });

  test(
    'sends course context and conversation to the configured model',
    () async {
      late Map<String, dynamic> requestBody;
      final service = AiTutorService(
        endpoint: Uri.parse('https://tutor.example/v1/chat/completions'),
        model: 'test-model',
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.host, 'tutor.example');
          requestBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'choices': [
                  {
                    'message': {'content': 'Сначала объяви переменную.'},
                  },
                ],
              }),
            ),
            200,
          );
        }),
      );

      final answer = await service.reply(
        course: ProgrammingCourse.python,
        conversation: const [
          TutorMessage(role: 'user', content: 'Как создать переменную?'),
        ],
      );

      expect(answer, 'Сначала объяви переменную.');
      expect(requestBody['model'], 'test-model');
      final messages = requestBody['messages'] as List<dynamic>;
      expect(messages.first['role'], 'system');
      expect(messages.first['content'], contains('Python'));
      expect(messages.first['content'], contains('Материалы курса'));
      expect(messages.last, {
        'role': 'user',
        'content': 'Как создать переменную?',
      });
    },
  );

  test('reports an unsuccessful API response', () async {
    final service = AiTutorService(
      endpoint: Uri.parse('https://tutor.example/chat'),
      client: MockClient((_) async => http.Response('unavailable', 503)),
    );

    expect(
      () => service.reply(
        course: ProgrammingCourse.python,
        conversation: const [TutorMessage(role: 'user', content: 'Помоги')],
      ),
      throwsA(
        isA<AiTutorException>().having(
          (error) => error.message,
          'message',
          contains('503'),
        ),
      ),
    );
  });
}
