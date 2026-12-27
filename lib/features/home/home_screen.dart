import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/learning_progress.dart';
import '../../core/programming_courses.dart';
import '../../core/python_course.dart';
import '../../shared/ui_components.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.userName,
    required this.progress,
    required this.avatarPath,
    required this.language,
    required this.onLanguageChanged,
    required this.onSelectTab,
    required this.onOpenProfile,
    required this.onOpenAiAssistant,
    super.key,
  });

  final String userName;
  final LearningProgress progress;
  final String? avatarPath;
  final ProgrammingLanguage language;
  final ValueChanged<ProgrammingLanguage> onLanguageChanged;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenAiAssistant;

  CourseLesson? get _nextLesson {
    for (final lesson in ProgrammingCourse.forLanguage(language).lessons) {
      if (!progress.completedLessonIds.contains(lesson.id)) return lesson;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final course = ProgrammingCourse.forLanguage(language);
    final completedLessons = course.lessons
        .where((lesson) => progress.completedLessonIds.contains(lesson.id))
        .length;
    final completedPractices = course.lessons
        .where((lesson) => progress.completedPracticeIds.contains(lesson.id))
        .length;
    final totalLessons = course.lessons.length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 15, 22, 28),
        children: [
          Row(
            children: [
              const BrandMark(),
              const Spacer(),
              IconButton(
                onPressed: onOpenProfile,
                tooltip: 'Открыть профиль',
                icon: Avatar(size: 44, imagePath: avatarPath),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 27),
          Text(
            'Привет, $userName 👋',
            style: TextStyle(
              color: colors.ink,
              fontWeight: FontWeight.w800,
              fontSize: 27,
              letterSpacing: -.7,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Выбери язык и учись спокойно, по шагам.',
            style: TextStyle(color: colors.muted, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 17),
          ProgrammingLanguageSelector(
            language: language,
            onChanged: onLanguageChanged,
          ),
          const SizedBox(height: 18),
          _AiAssistantCard(language: language, onTap: onOpenAiAssistant),
          const SizedBox(height: 18),
          _CourseProgressCard(
            completedLessons: completedLessons,
            totalLessons: totalLessons,
            languageName: language.label,
            onTap: () => onSelectTab(1),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              const SectionTitle('Твой следующий шаг'),
              const Spacer(),
              TextButton(
                onPressed: () => onSelectTab(1),
                child: Text(
                  'Все уроки',
                  style: TextStyle(
                    color: colors.deepGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          if (_nextLesson case final lesson?)
            _NextLessonCard(
              lesson: lesson,
              lessonNumber: course.lessons.indexOf(lesson) + 1,
              onTap: () => onSelectTab(1),
            )
          else
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.softGreen,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'Ты прошёл все уроки курса. Отличная работа!',
                style: TextStyle(
                  color: colors.deepGreen,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ),
          const SizedBox(height: 23),
          const SectionTitle('Твои результаты'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ResultCard(
                  icon: Icons.menu_book_rounded,
                  label: 'Уроки',
                  value: '$completedLessons',
                  color: colors.deepGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultCard(
                  icon: Icons.code_rounded,
                  label: 'Задачи',
                  value: '$completedPractices',
                  color: colors.coral,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ResultCard(
                  icon: Icons.bolt_rounded,
                  label: 'Квизы',
                  value: '${progress.quizAttempts}',
                  color: colors.sky,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Результаты курса обновляются, когда ты проходишь уроки и выполняешь задания.',
            style: TextStyle(color: colors.muted, fontSize: 14, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _AiAssistantCard extends StatelessWidget {
  const _AiAssistantCard({required this.language, required this.onTap});

  final ProgrammingLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const Key('open-ai-assistant'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.softGreen,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: colors.deepGreen,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ИИ-наставник',
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Спроси про ${language.label} — объясню по шагам',
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseProgressCard extends StatelessWidget {
  const _CourseProgressCard({
    required this.completedLessons,
    required this.totalLessons,
    required this.languageName,
    required this.onTap,
  });

  final int completedLessons;
  final int totalLessons;
  final String languageName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fraction = totalLessons == 0 ? 0.0 : completedLessons / totalLessons;
    final isStarted = completedLessons > 0;

    return Material(
      color: Theme.of(context).brightness == Brightness.dark
          ? colors.codeSurface
          : colors.deepGreen,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const DarkPill(
                          icon: Icons.school_rounded,
                          label: 'КУРС С НУЛЯ',
                        ),
                        const SizedBox(height: 16),
                        Text(
                          languageName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          isStarted
                              ? 'Ты уже учишься!'
                              : 'Начни с первой команды',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$completedLessons из $totalLessons уроков пройдено',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .82),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 76,
                          height: 76,
                          child: CircularProgressIndicator(
                            value: fraction,
                            strokeWidth: 7,
                            backgroundColor: Colors.white.withValues(
                              alpha: .16,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.green,
                            ),
                          ),
                        ),
                        Text(
                          '${(fraction * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: .18),
                  valueColor: AlwaysStoppedAnimation<Color>(colors.green),
                ),
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Text(
                    'Уроки, практика и квизы',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .82),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Spacer(),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: colors.green,
                    size: 19,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({
    required this.lesson,
    required this.lessonNumber,
    required this.onTap,
  });

  final CourseLesson lesson;
  final int lessonNumber;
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
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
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
                      'Урок $lessonNumber',
                      style: TextStyle(
                        color: colors.deepGreen,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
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
                      style: TextStyle(color: colors.muted, fontSize: 14),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.muted, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 11),
          Text(
            value,
            style: TextStyle(
              color: colors.ink,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: colors.muted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
