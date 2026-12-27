import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/ai_chat.dart';
import '../../core/programming_courses.dart';

const _configuredEndpoint = String.fromEnvironment(
  'AI_ASSISTANT_ENDPOINT',
  defaultValue: 'http://10.0.2.2:11434/v1/chat/completions',
);
const _configuredModel = String.fromEnvironment(
  'AI_ASSISTANT_MODEL',
  defaultValue: 'gemma3:1b',
);

class AiTutorException implements Exception {
  const AiTutorException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AiTutorService {
  AiTutorService({http.Client? client, this.endpoint, String? model})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _model = model ?? _configuredModel;

  final http.Client _client;
  final bool _ownsClient;
  final Uri? endpoint;
  final String _model;

  Uri? get _resolvedEndpoint =>
      endpoint ?? Uri.tryParse(_configuredEndpoint.trim());

  Uri? get effectiveEndpoint => _resolvedEndpoint;
  String get modelName => _model;

  bool get isConfigured {
    final uri = _resolvedEndpoint;
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  Future<void> checkConnection() async {
    if (!isConfigured) {
      throw const AiTutorException('Укажи корректный AI_ASSISTANT_ENDPOINT.');
    }

    final endpoint = _resolvedEndpoint!;
    final tagsUri = endpoint.replace(
      path: '/api/tags',
      query: null,
      fragment: null,
    );
    late final http.Response response;
    try {
      response = await _client.get(tagsUri).timeout(const Duration(seconds: 4));
    } on Exception catch (error) {
      throw AiTutorException(
        'Нет связи с Ollama по ${endpoint.origin}. Убедись, что Ollama '
        'запущена и доступна эмулятору ($error).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiTutorException(
        'Ollama ответила ошибкой (${response.statusCode}) при проверке.',
      );
    }

    late final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on Object {
      throw const AiTutorException(
        'Ollama вернула некорректный ответ при проверке подключения.',
      );
    }
    if (decoded is! Map<String, dynamic> || decoded['models'] is! List) {
      throw const AiTutorException(
        'Ответ Ollama не содержит списка установленных моделей.',
      );
    }

    final models = decoded['models'] as List<dynamic>;
    final isModelInstalled = models.any(
      (model) =>
          model is Map && (model['name'] == _model || model['model'] == _model),
    );
    if (!isModelInstalled) {
      throw AiTutorException(
        'Ollama доступна, но модель $_model не найдена. '
        'Выполни в терминале: ollama pull $_model',
      );
    }
  }

  Future<String> reply({
    required ProgrammingCourse course,
    required List<TutorMessage> conversation,
  }) async {
    if (!isConfigured) {
      throw const AiTutorException(
        'ИИ не подключён. Настрой AI_ASSISTANT_ENDPOINT — адрес защищённого '
        'серверного API.',
      );
    }

    final uri = _resolvedEndpoint!;
    final payload = {
      'model': _model,
      'messages': [
        {'role': 'system', 'content': _systemPrompt(course)},
        for (final message in conversation) message.toJson(),
      ],
    };

    late final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 45));
    } on Exception catch (error) {
      throw AiTutorException('Не удалось связаться с ИИ: $error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String? serverMessage;
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> && decoded['error'] is String) {
          serverMessage = (decoded['error'] as String).trim();
          if (serverMessage.length > 180) {
            serverMessage = '${serverMessage.substring(0, 180)}…';
          }
        }
      } on FormatException {
        // Keep the HTTP status when the server does not return JSON.
      }
      throw AiTutorException(
        'Ollama вернула ошибку (${response.statusCode})'
        '${serverMessage == null || serverMessage.isEmpty ? '.' : ': $serverMessage'}',
      );
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final content = decoded['choices'][0]['message']['content'];
      if (content is! String || content.trim().isEmpty) {
        throw const FormatException('Пустой ответ');
      }
      return content.trim();
    } on Object {
      throw const AiTutorException(
        'Сервер ИИ вернул ответ в неподдерживаемом формате.',
      );
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }

  String _systemPrompt(ProgrammingCourse course) {
    final lessons = course.lessons
        .map(
          (lesson) =>
              '- ${lesson.title}: ${lesson.summary} ${lesson.explanation} '
              'Пример: ${lesson.exampleCode}',
        )
        .join('\n');
    return '''
Ты — доброжелательный ИИ-наставник приложения «Кодовый сад», обучающий новичка программированию на ${course.title}.
Отвечай на русском, спокойно и понятно, небольшими шагами. Учитывай историю диалога.
Сначала помогай ученику самостоятельно разобраться: задавай наводящие вопросы и объясняй ошибки, а не выдавай готовое решение учебного задания сразу.
Используй корректные примеры на ${course.title}. Если вопрос не про программирование, вежливо верни разговор к обучению.
Материалы курса:
$lessons
''';
  }
}
