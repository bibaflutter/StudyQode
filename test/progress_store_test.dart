import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/core/learning_progress.dart';
import 'package:app/data/local_progress_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves progress separately for each learner email', () async {
    const store = LocalProgressStore();

    final newLearner = await store.load(
      'Alex@example.com',
      initialDisplayName: 'Алекс',
    );
    expect(newLearner.completedLessonIds, isEmpty);
    expect(newLearner.completedPracticeIds, isEmpty);
    expect(newLearner.quizAttempts, 0);

    final updated = newLearner
        .completeLesson('print')
        .completePractice('print')
        .recordQuizResult(score: 5, total: 8);
    expect(await store.save('Alex@example.com', updated), isTrue);

    final restored = await store.load(
      ' alex@EXAMPLE.com ',
      initialDisplayName: 'Другое имя',
    );
    expect(restored.displayName, 'Алекс');
    expect(restored.completedLessonIds, contains('print'));
    expect(restored.completedPracticeIds, contains('print'));
    expect(restored.bestQuizScore, 5);
    expect(restored.quizAttempts, 1);

    final otherLearner = await store.load(
      'other@example.com',
      initialDisplayName: 'Другой ученик',
    );
    expect(otherLearner.displayName, 'Другой ученик');
    expect(otherLearner.completedLessonIds, isEmpty);
    expect(otherLearner.quizAttempts, 0);
  });

  test('keeps the better quiz result', () {
    const progress = LearningProgress(displayName: 'Алекс');
    final firstAttempt = progress.recordQuizResult(score: 6, total: 8);
    final secondAttempt = firstAttempt.recordQuizResult(score: 5, total: 8);

    expect(secondAttempt.bestQuizScore, 6);
    expect(secondAttempt.bestQuizTotal, 8);
    expect(secondAttempt.quizAttempts, 2);
  });

  test('progress map round-trips the full learning model', () {
    const progress = LearningProgress(
      displayName: 'Алекс',
      completedLessonIds: {'java-output', 'python-output'},
      completedPracticeIds: {'java-output'},
      bestQuizScore: 4,
      bestQuizTotal: 5,
      quizAttempts: 3,
    );

    final restored = LearningProgress.fromMap(progress.toMap());

    expect(restored.displayName, progress.displayName);
    expect(restored.completedLessonIds, progress.completedLessonIds);
    expect(restored.completedPracticeIds, progress.completedPracticeIds);
    expect(restored.bestQuizScore, progress.bestQuizScore);
    expect(restored.bestQuizTotal, progress.bestQuizTotal);
    expect(restored.quizAttempts, progress.quizAttempts);
  });
}
