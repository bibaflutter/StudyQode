import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/learning_progress.dart';

abstract interface class CloudProgressStore {
  Future<LearningProgress?> load(String uid);

  Future<void> save(String uid, LearningProgress progress);
}

class FirestoreProgressFailure implements Exception {
  const FirestoreProgressFailure(this.message);

  final String message;
}

class FirestoreProgressStore implements CloudProgressStore {
  FirestoreProgressStore({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _progressDocument(String uid) {
    if (uid.trim().isEmpty) {
      throw ArgumentError.value(uid, 'uid', 'Must not be empty.');
    }
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('progress')
        .doc('learning');
  }

  @override
  Future<LearningProgress?> load(String uid) async {
    try {
      final snapshot = await _progressDocument(uid).get();
      final data = snapshot.data();
      return data == null ? null : LearningProgress.fromMap(data);
    } on FirebaseException catch (error) {
      throw FirestoreProgressFailure(_messageForCode(error.code));
    }
  }

  @override
  Future<void> save(String uid, LearningProgress progress) async {
    try {
      await _progressDocument(
        uid,
      ).set({...progress.toMap(), 'updatedAt': FieldValue.serverTimestamp()});
    } on FirebaseException catch (error) {
      throw FirestoreProgressFailure(_messageForCode(error.code));
    }
  }

  String _messageForCode(String code) {
    return switch (code) {
      'permission-denied' => 'Firestore запретил доступ. Проверьте опубликованные правила безопасности.',
      'unavailable' =>
        'Firestore временно недоступен. Проверьте интернет и попробуйте снова.',
      'failed-precondition' =>
        'Firestore не настроен для проекта. Проверьте настройки базы данных.',
      _ => 'Не удалось загрузить или сохранить учебный прогресс в Firestore.',
    };
  }
}
