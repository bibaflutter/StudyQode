import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/learning_progress.dart';
import '../../core/programming_courses.dart';
import '../../core/python_answer_checker.dart';
import '../../core/python_course.dart';
import '../../shared/ui_components.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({
    required this.progress,
    required this.onPracticeCompleted,
    required this.language,
    required this.onLanguageChanged,
    super.key,
  });

  final LearningProgress progress;
  final Future<bool> Function(String lessonId) onPracticeCompleted;
  final ProgrammingLanguage language;
  final ValueChanged<ProgrammingLanguage> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final course = ProgrammingCourse.forLanguage(language);
    final completedCount = course.lessons
        .where((lesson) => progress.completedPracticeIds.contains(lesson.id))
        .length;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 21, 22, 28),
        children: [
          const Eyebrow('УЧИМСЯ НА ПРИМЕРАХ'),
          const SizedBox(height: 8),
          const PageTitle('Практика'),
          const SizedBox(height: 9),
          Text(
            'Небольшие задания идут в том же порядке, что и уроки ${language.label}. Ошибаться можно — подсказка поможет.',
            style: TextStyle(color: colors.muted, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 16),
          ProgrammingLanguageSelector(
            language: language,
            onChanged: onLanguageChanged,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.softGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Выполнено заданий: $completedCount из ${course.lessons.length}',
              style: TextStyle(
                color: colors.deepGreen,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const SectionTitle('Выбери урок и попробуй'),
          const SizedBox(height: 12),
          for (var index = 0; index < course.lessons.length; index++) ...[
            _PracticeCard(
              lesson: course.lessons[index],
              index: index,
              completed: progress.completedPracticeIds.contains(
                course.lessons[index].id,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _PracticeDetailScreen(
                    lesson: course.lessons[index],
                    index: index,
                    completed: progress.completedPracticeIds.contains(
                      course.lessons[index].id,
                    ),
                    totalCount: course.lessons.length,
                    language: language,
                    onCompleted: onPracticeCompleted,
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

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({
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
                      'ЗАДАНИЕ ${index + 1}',
                      style: TextStyle(
                        color: colors.deepGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.practiceTitle,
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
                color: completed ? colors.deepGreen : colors.muted,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PracticeDetailScreen extends StatefulWidget {
  const _PracticeDetailScreen({
    required this.lesson,
    required this.index,
    required this.completed,
    required this.totalCount,
    required this.language,
    required this.onCompleted,
  });

  final CourseLesson lesson;
  final int index;
  final bool completed;
  final int totalCount;
  final ProgrammingLanguage language;
  final Future<bool> Function(String lessonId) onCompleted;

  @override
  State<_PracticeDetailScreen> createState() => _PracticeDetailScreenState();
}

class _PracticeDetailScreenState extends State<_PracticeDetailScreen> {
  late final TextEditingController _codeController;
  bool? _isCorrect;
  bool _isSaving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(
      text: widget.lesson.practiceStarterCode,
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _checkAnswer() async {
    final isCorrect = widget.language == ProgrammingLanguage.python
        ? PythonAnswerChecker.matches(
            _codeController.text,
            widget.lesson.expectedCode,
          )
        : CourseAnswerChecker.matches(
            _codeController.text,
            widget.lesson.expectedCode,
          );
    setState(() {
      _isCorrect = isCorrect;
      _isSaving = isCorrect;
    });

    if (!isCorrect) return;

    final saved = await widget.onCompleted(widget.lesson.id);
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _saved = saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lesson = widget.lesson;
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
            const SizedBox(height: 13),
            Eyebrow('ЗАДАНИЕ ${widget.index + 1} ИЗ ${widget.totalCount}'),
            const SizedBox(height: 8),
            Text(
              lesson.practiceTitle,
              style: TextStyle(
                color: colors.ink,
                fontSize: 28,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              lesson.practiceInstructions,
              style: TextStyle(color: colors.ink, fontSize: 17, height: 1.5),
            ),
            const SizedBox(height: 18),
            const CodeExampleLabel(label: 'ТВОЙ КОД'),
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.codeSurface,
                borderRadius: BorderRadius.circular(17),
              ),
              child: TextField(
                key: const Key('practice-editor'),
                controller: _codeController,
                minLines: 5,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.none,
                autocorrect: false,
                enableSuggestions: false,
                smartDashesType: SmartDashesType.disabled,
                smartQuotesType: SmartQuotesType.disabled,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: colors.codeText,
                  fontSize: 16,
                  height: 1.65,
                  fontFamily: 'monospace',
                ),
                cursorColor: colors.green,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Напиши здесь свой код',
                  hintStyle: TextStyle(color: colors.muted),
                ),
              ),
            ),
            const SizedBox(height: 13),
            Text(
              'Можно писать по-русски. Проверка не зависит от пробелов и вида кавычек, но пока не запускает код.',
              style: TextStyle(color: colors.muted, fontSize: 14, height: 1.45),
            ),
            const SizedBox(height: 14),
            if (_isCorrect == false)
              FeedbackCard(
                icon: Icons.lightbulb_outline_rounded,
                text: 'Пока не совсем. ${lesson.hint}',
                color: colors.warningSurface,
                foregroundColor: colors.warning,
              )
            else if (_saved)
              FeedbackCard(
                icon: Icons.check_circle_outline_rounded,
                text: 'Верно! Задание выполнено и сохранено.',
                color: colors.softGreen,
              )
            else if (widget.completed)
              FeedbackCard(
                icon: Icons.check_circle_outline_rounded,
                text:
                    'Ты уже выполнял это задание. Можешь потренироваться ещё.',
                color: colors.softGreen,
              ),
            const SizedBox(height: 15),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _checkAnswer,
                icon: _isSaving
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.play_arrow_rounded),
                label: Text(_isSaving ? 'Сохраняю...' : 'Проверить ответ'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.deepGreen,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 13),
            Text(
              'Подсказка: проверь кавычки, скобки и отступы.',
              style: TextStyle(color: colors.muted, fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
