import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/learning_progress.dart';
import '../../core/programming_courses.dart';
import '../../core/python_course.dart';
import '../../shared/ui_components.dart';

class TheoryScreen extends StatelessWidget {
  const TheoryScreen({
    required this.progress,
    required this.onLessonCompleted,
    required this.language,
    required this.onLanguageChanged,
    super.key,
  });

  final LearningProgress progress;
  final Future<bool> Function(String lessonId) onLessonCompleted;
  final ProgrammingLanguage language;
  final ValueChanged<ProgrammingLanguage> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final course = ProgrammingCourse.forLanguage(language);
    final completedCount = course.lessons
        .where((lesson) => progress.completedLessonIds.contains(lesson.id))
        .length;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 21, 22, 28),
        children: [
          const Eyebrow('ПОНЯТНЫЙ ПУТЬ С НУЛЯ'),
          const SizedBox(height: 8),
          PageTitle('Теория ${language.label}'),
          const SizedBox(height: 9),
          Text(
            '${course.lessons.length} коротких уроков: ${course.description}',
            style: TextStyle(color: colors.muted, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 17),
          ProgrammingLanguageSelector(
            language: language,
            onChanged: onLanguageChanged,
          ),
          const SizedBox(height: 17),
          _TheoryProgressCard(
            completedCount: completedCount,
            totalCount: course.lessons.length,
          ),
          const SizedBox(height: 23),
          const SectionTitle('Уроки — по порядку'),
          const SizedBox(height: 12),
          for (var index = 0; index < course.lessons.length; index++) ...[
            _LessonCard(
              lesson: course.lessons[index],
              index: index,
              completed: progress.completedLessonIds.contains(
                course.lessons[index].id,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _LessonDetailScreen(
                    lesson: course.lessons[index],
                    index: index,
                    completed: progress.completedLessonIds.contains(
                      course.lessons[index].id,
                    ),
                    totalCount: course.lessons.length,
                    onCompleted: onLessonCompleted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }
}

class _TheoryProgressCard extends StatelessWidget {
  const _TheoryProgressCard({
    required this.completedCount,
    required this.totalCount,
  });

  final int completedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final value = totalCount == 0 ? 0.0 : completedCount / totalCount;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.softGreen,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Пройдено уроков: $completedCount из $totalCount',
            style: TextStyle(
              color: colors.deepGreen,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: colors.card,
              valueColor: AlwaysStoppedAnimation<Color>(colors.deepGreen),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Можно возвращаться к любому уроку и повторять его.',
            style: TextStyle(
              color: colors.deepGreen,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.index,
    required this.completed,
    required this.onTap,
  });

  final CourseLesson lesson;
  final int index;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.accentSurface(
                    lesson.color,
                    brightness: Theme.of(context).brightness,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(lesson.icon, color: colors.deepGreen, size: 25),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'УРОК ${index + 1}',
                      style: TextStyle(
                        color: colors.deepGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.title,
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.summary,
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Icon(
                completed
                    ? Icons.check_circle_rounded
                    : Icons.chevron_right_rounded,
                color: completed ? colors.teal : colors.muted,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonDetailScreen extends StatelessWidget {
  const _LessonDetailScreen({
    required this.lesson,
    required this.index,
    required this.completed,
    required this.totalCount,
    required this.onCompleted,
  });

  final CourseLesson lesson;
  final int index;
  final bool completed;
  final int totalCount;
  final Future<bool> Function(String lessonId) onCompleted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              alignment: Alignment.centerLeft,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(height: 15),
            Eyebrow('УРОК ${index + 1} ИЗ $totalCount'),
            const SizedBox(height: 9),
            Text(
              lesson.title,
              style: TextStyle(
                color: colors.ink,
                fontSize: 29,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -.7,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              lesson.explanation,
              style: TextStyle(color: colors.ink, fontSize: 17, height: 1.55),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.softGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: colors.deepGreen,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      lesson.analogy,
                      style: TextStyle(
                        color: colors.deepGreen,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 19),
            const CodeExampleLabel(),
            const SizedBox(height: 9),
            CodeBlock(code: lesson.exampleCode),
            const SizedBox(height: 18),
            Text(
              'ПОПРОБУЙ САМ',
              style: TextStyle(
                color: colors.deepGreen,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: .7,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              lesson.practiceInstructions,
              style: TextStyle(color: colors.ink, fontSize: 16, height: 1.45),
            ),
            const SizedBox(height: 19),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: completed
                    ? () => Navigator.of(context).pop()
                    : () async {
                        final saved = await onCompleted(lesson.id);
                        if (!context.mounted || !saved) return;
                        Navigator.of(context).pop();
                      },
                icon: Icon(
                  completed ? Icons.check_circle_rounded : Icons.done_rounded,
                ),
                label: Text(
                  completed ? 'Урок уже пройден' : 'Отметить урок пройденным',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.deepGreen,
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
