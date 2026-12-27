import 'dart:convert';

class LearningProgress {
  const LearningProgress({
    required this.displayName,
    this.completedLessonIds = const {},
    this.completedPracticeIds = const {},
    this.bestQuizScore = 0,
    this.bestQuizTotal = 0,
    this.quizAttempts = 0,
  });

  final String displayName;
  final Set<String> completedLessonIds;
  final Set<String> completedPracticeIds;
  final int bestQuizScore;
  final int bestQuizTotal;
  final int quizAttempts;

  LearningProgress copyWith({
    String? displayName,
    Set<String>? completedLessonIds,
    Set<String>? completedPracticeIds,
    int? bestQuizScore,
    int? bestQuizTotal,
    int? quizAttempts,
  }) {
    return LearningProgress(
      displayName: displayName ?? this.displayName,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      completedPracticeIds: completedPracticeIds ?? this.completedPracticeIds,
      bestQuizScore: bestQuizScore ?? this.bestQuizScore,
      bestQuizTotal: bestQuizTotal ?? this.bestQuizTotal,
      quizAttempts: quizAttempts ?? this.quizAttempts,
    );
  }

  LearningProgress completeLesson(String lessonId) {
    return copyWith(completedLessonIds: {...completedLessonIds, lessonId});
  }

  LearningProgress completePractice(String lessonId) {
    return copyWith(completedPracticeIds: {...completedPracticeIds, lessonId});
  }

  LearningProgress recordQuizResult({required int score, required int total}) {
    final isNewBest =
        bestQuizTotal == 0 || score * bestQuizTotal > bestQuizScore * total;
    return copyWith(
      bestQuizScore: isNewBest ? score : bestQuizScore,
      bestQuizTotal: isNewBest ? total : bestQuizTotal,
      quizAttempts: quizAttempts + 1,
    );
  }

  String toJson() {
    return jsonEncode(toMap());
  }

  Map<String, Object> toMap() {
    return {
      'displayName': displayName,
      'completedLessonIds': completedLessonIds.toList()..sort(),
      'completedPracticeIds': completedPracticeIds.toList()..sort(),
      'bestQuizScore': bestQuizScore,
      'bestQuizTotal': bestQuizTotal,
      'quizAttempts': quizAttempts,
    };
  }

  factory LearningProgress.fromJson(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Learning progress must be a JSON object.');
    }
    return LearningProgress.fromMap(decoded);
  }

  factory LearningProgress.fromMap(Map<String, dynamic> decoded) {
    return LearningProgress(
      displayName: _readString(decoded, 'displayName'),
      completedLessonIds: _readStringSet(decoded, 'completedLessonIds'),
      completedPracticeIds: _readStringSet(decoded, 'completedPracticeIds'),
      bestQuizScore: _readNonNegativeInt(decoded, 'bestQuizScore'),
      bestQuizTotal: _readNonNegativeInt(decoded, 'bestQuizTotal'),
      quizAttempts: _readNonNegativeInt(decoded, 'quizAttempts'),
    );
  }

  static String _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      throw FormatException('Learning progress field "$key" must be a string.');
    }
    return value;
  }

  static Set<String> _readStringSet(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! List || value.any((item) => item is! String)) {
      throw FormatException(
        'Learning progress field "$key" must be a list of strings.',
      );
    }
    return value.cast<String>().toSet();
  }

  static int _readNonNegativeInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int || value < 0) {
      throw FormatException(
        'Learning progress field "$key" must be a non-negative integer.',
      );
    }
    return value;
  }
}
