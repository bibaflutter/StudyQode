import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/learning_progress.dart';

class LocalProgressStore {
  const LocalProgressStore();

  Future<LearningProgress> load(
    String userId, {
    required String initialDisplayName,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_keyFor(userId));
    if (stored == null) {
      final initialProgress = LearningProgress(displayName: initialDisplayName);
      final saved = await preferences.setString(
        _keyFor(userId),
        initialProgress.toJson(),
      );
      if (!saved) {
        throw StateError('Could not create local learning progress.');
      }
      return initialProgress;
    }
    return LearningProgress.fromJson(stored);
  }

  Future<bool> save(String userId, LearningProgress progress) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setString(_keyFor(userId), progress.toJson());
  }

  String _keyFor(String userId) {
    final normalizedUserId = userId.trim().toLowerCase();
    final encodedUserId = base64Url.encode(utf8.encode(normalizedUserId));
    return 'learning_progress_$encodedUserId';
  }
}
