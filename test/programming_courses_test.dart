import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/programming_courses.dart';

void main() {
  test('each available language has lessons and matching quiz questions', () {
    final lessonIds = <String>{};

    for (final language in ProgrammingLanguage.values) {
      final course = ProgrammingCourse.forLanguage(language);
      final courseLessonIds = course.lessons.map((lesson) => lesson.id).toSet();

      expect(course.lessons, isNotEmpty);
      expect(course.quizQuestions, isNotEmpty);
      expect(courseLessonIds.length, course.lessons.length);
      expect(lessonIds.intersection(courseLessonIds), isEmpty);
      expect(
        course.quizQuestions.every(
          (question) => courseLessonIds.contains(question.lessonId),
        ),
        isTrue,
      );
      lessonIds.addAll(courseLessonIds);
    }

    expect(
      ProgrammingCourse.allQuizQuestions.length,
      ProgrammingCourse.all.fold<int>(
        0,
        (total, course) => total + course.quizQuestions.length,
      ),
    );
  });
}
