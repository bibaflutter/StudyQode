import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/authentication_service.dart';
import '../../core/learning_progress.dart';
import '../../core/programming_courses.dart';
import '../../data/firestore_progress_store.dart';
import '../../data/local_ai_chat_store.dart';
import '../../data/local_progress_store.dart';
import '../../data/local_settings_store.dart';
import '../../features/home/home_screen.dart';
import '../../features/ai_tutor/ai_tutor_screen.dart';
import '../../features/practice/practice_screen.dart';
import '../../features/quiz/quiz_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/theory/theory_screen.dart';

class LearningShell extends StatefulWidget {
  const LearningShell({
    required this.userName,
    required this.userEmail,
    required this.userPhoneNumber,
    required this.userId,
    required this.onPhoneLinkRequested,
    required this.onPhoneCodeConfirmed,
    required this.onPhoneVerified,
    required this.onPhoneVerificationCancelled,
    required this.cloudProgressStore,
    required this.isGuest,
    required this.selectedTab,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onTabSelected,
    required this.onSignOut,
    super.key,
  });

  final String userName;
  final String userEmail;
  final String? userPhoneNumber;
  final String userId;
  final Future<void> Function(
    String phoneNumber,
    PhoneVerificationCallbacks callbacks,
  )
  onPhoneLinkRequested;
  final Future<AuthAccount> Function(String smsCode) onPhoneCodeConfirmed;
  final Future<void> Function(AuthAccount account) onPhoneVerified;
  final VoidCallback onPhoneVerificationCancelled;
  final CloudProgressStore cloudProgressStore;
  final bool isGuest;
  final int selectedTab;
  final ThemeMode themeMode;
  final Future<bool> Function(ThemeMode mode) onThemeModeChanged;
  final ValueChanged<int> onTabSelected;
  final Future<String?> Function() onSignOut;

  @override
  State<LearningShell> createState() => _LearningShellState();
}

class _LearningShellState extends State<LearningShell> {
  static const _progressStore = LocalProgressStore();
  static const _settingsStore = LocalSettingsStore();

  late Future<LearningProgress> _progressFuture;
  LearningProgress _progress = const LearningProgress(displayName: '');
  String? _avatarPath;
  bool _loaded = false;
  bool _aiTabInitialized = false;
  ProgrammingLanguage _language = ProgrammingLanguage.python;

  @override
  void initState() {
    super.initState();
    _progressFuture = _loadProgress();
    _loadAvatarPath();
  }

  @override
  void didUpdateWidget(covariant LearningShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedTab == 4) _aiTabInitialized = true;
    if (oldWidget.userId != widget.userId) {
      _loaded = false;
      _avatarPath = null;
      _progressFuture = _loadProgress();
      _loadAvatarPath();
    }
  }

  Future<LearningProgress> _loadProgress() {
    if (widget.isGuest) {
      return _progressStore.load(
        widget.userId,
        initialDisplayName: widget.userName,
      );
    }
    return _loadCloudProgress();
  }

  Future<LearningProgress> _loadCloudProgress() async {
    final cloudProgress = await widget.cloudProgressStore.load(widget.userId);
    if (cloudProgress != null) return cloudProgress;

    final legacyLocalProgress = await _progressStore.load(
      widget.userEmail,
      initialDisplayName: widget.userName,
    );
    await widget.cloudProgressStore.save(widget.userId, legacyLocalProgress);
    return legacyLocalProgress;
  }

  Future<void> _loadAvatarPath() async {
    try {
      final path = await _settingsStore.loadAvatarPath(widget.userId);
      if (mounted) setState(() => _avatarPath = path);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Не удалось загрузить фото профиля: $error')),
        );
    }
  }

  Future<bool> _saveProgress(LearningProgress next) async {
    try {
      if (widget.isGuest) {
        final saved = await _progressStore.save(widget.userId, next);
        if (!saved) {
          _showProgressSaveError();
          return false;
        }
      } else {
        await widget.cloudProgressStore.save(widget.userId, next);
      }
    } on FirestoreProgressFailure catch (failure) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
      return false;
    }
    if (!mounted) return false;

    setState(() => _progress = next);
    return true;
  }

  void _showProgressSaveError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Не удалось сохранить прогресс. Попробуй ещё раз.'),
        ),
      );
  }

  Future<bool> _recordLesson(String lessonId) {
    if (_progress.completedLessonIds.contains(lessonId)) {
      return Future.value(true);
    }
    return _saveProgress(_progress.completeLesson(lessonId));
  }

  Future<bool> _recordPractice(String lessonId) {
    if (_progress.completedPracticeIds.contains(lessonId)) {
      return Future.value(true);
    }
    return _saveProgress(_progress.completePractice(lessonId));
  }

  Future<bool> _recordQuiz(int score, int total) {
    return _saveProgress(
      _progress.recordQuizResult(score: score, total: total),
    );
  }

  Future<bool> _saveDisplayName(String name) {
    return _saveProgress(_progress.copyWith(displayName: name));
  }

  void _updateAvatarPath(String? path) {
    setState(() => _avatarPath = path);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LearningProgress>(
      future: _progressFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ProgressLoadError(
            error: snapshot.error!,
            onRetry: () => setState(() {
              _loaded = false;
              _progressFuture = _loadProgress();
            }),
          );
        }
        if (!snapshot.hasData && !_loaded) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: context.appColors.deepGreen,
              ),
            ),
          );
        }

        if (!_loaded) {
          _progress = snapshot.data!;
          _loaded = true;
        }
        return _buildLearningShell(context, _progress);
      },
    );
  }

  Widget _buildLearningShell(BuildContext context, LearningProgress progress) {
    final colors = context.appColors;
    final pages = [
      HomeScreen(
        userName: progress.displayName,
        progress: progress,
        avatarPath: _avatarPath,
        language: _language,
        onLanguageChanged: _selectLanguage,
        onSelectTab: _selectTab,
        onOpenProfile: () => _selectTab(5),
        onOpenAiAssistant: () => _selectTab(4),
      ),
      TheoryScreen(
        progress: progress,
        onLessonCompleted: _recordLesson,
        language: _language,
        onLanguageChanged: _selectLanguage,
      ),
      PracticeScreen(
        progress: progress,
        onPracticeCompleted: _recordPractice,
        language: _language,
        onLanguageChanged: _selectLanguage,
      ),
      QuizScreen(
        progress: progress,
        onQuizCompleted: _recordQuiz,
        language: _language,
        onLanguageChanged: _selectLanguage,
      ),
      if (_aiTabInitialized || widget.selectedTab == 4)
        AiTutorScreen(
          key: ValueKey(widget.userId),
          userId: widget.userId,
          language: _language,
          chatStore: const LocalAiChatStore(),
        )
      else
        const SizedBox.shrink(),
      SettingsScreen(
        key: ValueKey(widget.userId),
        userId: widget.userId,
        userName: progress.displayName,
        userEmail: widget.userEmail,
        userPhoneNumber: widget.userPhoneNumber,
        isGuest: widget.isGuest,
        avatarPath: _avatarPath,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        onAvatarChanged: _updateAvatarPath,
        onNameChanged: _saveDisplayName,
        onSignOut: widget.onSignOut,
        onPhoneVerificationRequested: widget.onPhoneLinkRequested,
        onPhoneCodeConfirmed: widget.onPhoneCodeConfirmed,
        onPhoneVerified: widget.onPhoneVerified,
        onPhoneVerificationCancelled: widget.onPhoneVerificationCancelled,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: widget.selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.selectedTab,
        onDestinationSelected: _selectTab,
        backgroundColor: colors.card,
        indicatorColor: colors.softGreen,
        height: 74,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Теория',
          ),
          NavigationDestination(
            icon: Icon(Icons.code_rounded),
            selectedIcon: Icon(Icons.code_rounded),
            label: 'Практика',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt_rounded),
            label: 'Квиз',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy_rounded),
            label: 'ИИ',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }

  void _selectLanguage(ProgrammingLanguage language) {
    setState(() => _language = language);
  }

  void _selectTab(int index) {
    if (index == 4) setState(() => _aiTabInitialized = true);
    widget.onTabSelected(index);
  }
}

class _ProgressLoadError extends StatelessWidget {
  const _ProgressLoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, color: colors.deepGreen, size: 42),
              const SizedBox(height: 16),
              Text(
                'Не получилось открыть сохранённый прогресс.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$error',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.muted, fontSize: 13),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Попробовать ещё раз'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
