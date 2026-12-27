import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/core/ai_chat.dart';
import 'package:app/core/app_colors.dart';
import 'package:app/core/programming_courses.dart';
import 'package:app/features/ai_tutor/ai_tutor_screen.dart';
import 'package:app/features/ai_tutor/ai_tutor_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('sends and restores a saved conversation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_tutorApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ai-assistant-start-first-chat')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('ai-assistant-input')),
      'Объясни циклы',
    );
    await tester.tap(find.byKey(const Key('ai-assistant-send')));
    await tester.pumpAndSettle();

    expect(find.text('Объясни циклы'), findsNWidgets(2));
    expect(find.text('Цикл повторяет команды.'), findsOneWidget);

    await tester.tap(find.byTooltip('История переписок'));
    await tester.pumpAndSettle();
    expect(find.text('Объясни циклы'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_tutorApp());
    await tester.pumpAndSettle();

    expect(find.text('Объясни циклы'), findsOneWidget);
    await tester.tap(find.text('Объясни циклы'));
    await tester.pumpAndSettle();
    expect(find.text('Объясни циклы'), findsNWidgets(2));
    expect(find.text('Цикл повторяет команды.'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-assistant-input')))
          .enabled,
      isTrue,
    );
  });
}

Widget _tutorApp() {
  return MaterialApp(
    theme: ThemeData(extensions: const [AppColors.light]),
    home: AiTutorScreen(
      userId: 'learner-test',
      language: ProgrammingLanguage.python,
      service: _FakeAiTutorService(),
    ),
  );
}

class _FakeAiTutorService extends AiTutorService {
  _FakeAiTutorService()
    : super(client: MockClient((_) async => http.Response('{}', 200)));

  @override
  bool get isConfigured => true;

  @override
  String get modelName => 'test-model';

  @override
  Future<void> checkConnection() async {}

  @override
  Future<String> reply({
    required ProgrammingCourse course,
    required List<TutorMessage> conversation,
  }) async {
    return 'Цикл повторяет команды.';
  }
}
