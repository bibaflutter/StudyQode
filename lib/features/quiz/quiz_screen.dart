import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/learning_progress.dart';
import '../../core/programming_courses.dart';
import '../../core/python_course.dart';
import '../../shared/ui_components.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    required this.progress,
    required this.onQuizCompleted,
    required this.language,
    required this.onLanguageChanged,
    super.key,
  });

  final LearningProgress progress;
  final Future<bool> Function(int score, int total) onQuizCompleted;
  final ProgrammingLanguage language;
  final ValueChanged<ProgrammingLanguage> onLanguageChanged;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _questionIndex = 0;
  int? _selectedAnswer;
  int _score = 0;
  bool _answered = false;
  bool _finished = false;
  bool _saving = false;
  bool _isGeneralQuiz = false;

  List<_QuizQuestionEntry> get _questions {
    final courses = _isGeneralQuiz
        ? ProgrammingCourse.all
        : [ProgrammingCourse.forLanguage(widget.language)];
    return [
      for (final course in courses)
        for (final question in course.quizQuestions)
          _QuizQuestionEntry(language: course.language, question: question),
    ];
  }

  @override
  void didUpdateWidget(covariant QuizScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language && !_isGeneralQuiz) {
      _resetQuiz();
    }
  }

  void _resetQuiz() {
    _questionIndex = 0;
    _selectedAnswer = null;
    _score = 0;
    _answered = false;
    _finished = false;
    _saving = false;
  }

  void _submitAnswer() {
    if (_selectedAnswer == null) return;
    setState(() {
      _answered = true;
      if (_selectedAnswer == _questions[_questionIndex].question.answerIndex) {
        _score++;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
      return;
    }

    setState(() => _saving = true);
    final saved = await widget.onQuizCompleted(_score, _questions.length);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _finished = saved;
    });
  }

  void _restart() {
    setState(_resetQuiz);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (_finished) return _buildResult();

    final questionEntry = _questions[_questionIndex];
    final question = questionEntry.question;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 21, 22, 28),
        children: [
          Eyebrow(
            _isGeneralQuiz
                ? 'ОБЩИЙ КВИЗ ПО ВСЕМ ЯЗЫКАМ'
                : 'ВОПРОСЫ ПО УРОКАМ ${widget.language.label.toUpperCase()}',
          ),
          const SizedBox(height: 8),
          const PageTitle('Квиз'),
          const SizedBox(height: 9),
          Text(
            'Вспомни то, что уже встретил в теории и практике. Ошибка — тоже способ разобраться.',
            style: TextStyle(color: colors.muted, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 16),
          if (!_isGeneralQuiz) ...[
            ProgrammingLanguageSelector(
              language: widget.language,
              onChanged: widget.onLanguageChanged,
            ),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<bool>(
            initialValue: _isGeneralQuiz,
            decoration: InputDecoration(
              labelText: 'Режим квиза',
              filled: true,
              fillColor: colors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
            ),
            items: [
              DropdownMenuItem(
                value: false,
                child: Text('Квиз по ${widget.language.label}'),
              ),
              const DropdownMenuItem(
                value: true,
                child: Text('Общий квиз по всем языкам'),
              ),
            ],
            onChanged: (value) {
              if (value == null || value == _isGeneralQuiz) return;
              setState(() {
                _isGeneralQuiz = value;
                _resetQuiz();
              });
            },
          ),
          if (widget.progress.bestQuizTotal > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Твой лучший результат: ${widget.progress.bestQuizScore} из ${widget.progress.bestQuizTotal}',
              style: TextStyle(
                color: colors.deepGreen,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'ВОПРОС ${_questionIndex + 1} ИЗ ${_questions.length}',
                style: TextStyle(
                  color: colors.deepGreen,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: .6,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.check_circle_outline_rounded,
                size: 19,
                color: colors.deepGreen,
              ),
              const SizedBox(width: 6),
              Text(
                '$_score верно',
                style: TextStyle(
                  color: colors.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_questionIndex + 1) / _questions.length,
              minHeight: 7,
              backgroundColor: colors.softSurface,
              valueColor: AlwaysStoppedAnimation<Color>(colors.deepGreen),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(21),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: colors.softGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.psychology_alt_rounded,
                    color: colors.deepGreen,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  _isGeneralQuiz
                      ? '${questionEntry.language.label}: ${question.question}'
                      : question.question,
                  style: TextStyle(
                    color: colors.ink,
                    fontSize: 21,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < question.options.length; index++) ...[
            _QuizOption(
              label: question.options[index],
              letter: String.fromCharCode(65 + index),
              selected: _selectedAnswer == index,
              correct: _answered && index == question.answerIndex,
              incorrect:
                  _answered &&
                  _selectedAnswer == index &&
                  index != question.answerIndex,
              enabled: !_answered,
              onTap: () => setState(() => _selectedAnswer = index),
            ),
            const SizedBox(height: 9),
          ],
          if (_answered) ...[
            const SizedBox(height: 4),
            FeedbackCard(
              icon: _selectedAnswer == question.answerIndex
                  ? Icons.check_circle_outline_rounded
                  : Icons.lightbulb_outline_rounded,
              text: question.explanation,
              color: colors.softGreen,
            ),
            const SizedBox(height: 13),
          ],
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _saving || (!_answered && _selectedAnswer == null)
                  ? null
                  : _answered
                  ? _nextQuestion
                  : _submitAnswer,
              style: FilledButton.styleFrom(
                backgroundColor: colors.deepGreen,
                disabledBackgroundColor: colors.outline,
                disabledForegroundColor: colors.muted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                _saving
                    ? 'Сохраняю результат...'
                    : !_answered
                    ? 'Проверить ответ'
                    : _questionIndex == _questions.length - 1
                    ? 'Завершить квиз'
                    : 'Следующий вопрос',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final colors = context.appColors;
    final message = _score == _questions.length
        ? 'Отлично! Все ответы верные.'
        : _score > 0
        ? 'Хорошая работа!'
        : 'Теперь ты знаешь, что повторить.';
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: colors.softGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events_outlined,
                  color: colors.deepGreen,
                  size: 50,
                ),
              ),
              const SizedBox(height: 22),
              const Eyebrow('КВИЗ ЗАВЕРШЁН'),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 27,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Правильных ответов: $_score из ${_questions.length}.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.muted, fontSize: 17),
              ),
              if (widget.progress.bestQuizTotal > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Лучший результат: ${widget.progress.bestQuizScore} из ${widget.progress.bestQuizTotal}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.deepGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _restart,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text(
                    'Пройти квиз ещё раз',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.deepGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizQuestionEntry {
  const _QuizQuestionEntry({required this.language, required this.question});

  final ProgrammingLanguage language;
  final CourseQuizQuestion question;
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.label,
    required this.letter,
    required this.selected,
    required this.correct,
    required this.incorrect,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String letter;
  final bool selected;
  final bool correct;
  final bool incorrect;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderColor = correct
        ? colors.deepGreen
        : incorrect
        ? colors.error
        : selected
        ? colors.deepGreen
        : colors.outline;
    final backgroundColor = correct
        ? colors.softGreen
        : incorrect
        ? colors.errorSurface
        : selected
        ? colors.softSurface
        : colors.card;
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? colors.deepGreen : colors.softSurface,
                  shape: BoxShape.circle,
                ),
                child: selected
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.onPrimary,
                        size: 16,
                      )
                    : Text(
                        letter,
                        style: TextStyle(
                          color: colors.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: colors.ink,
                    fontSize: 16,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (correct)
                Icon(Icons.check_circle, color: colors.deepGreen, size: 21),
              if (incorrect)
                Icon(Icons.cancel_rounded, color: colors.error, size: 21),
            ],
          ),
        ),
      ),
    );
  }
}
