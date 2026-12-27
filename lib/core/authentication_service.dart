import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthAccount {
  const AuthAccount({
    required this.uid,
    required this.email,
    required this.displayName,
    this.phoneNumber,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? phoneNumber;
}

class PhoneVerificationCallbacks {
  const PhoneVerificationCallbacks({
    required this.onCodeSent,
    required this.onVerified,
    required this.onFailure,
    required this.onAutoRetrievalTimeout,
  });

  final void Function() onCodeSent;
  final Future<void> Function(AuthAccount account) onVerified;
  final void Function(String message) onFailure;
  final void Function() onAutoRetrievalTimeout;
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}

abstract interface class AuthenticationService {
  AuthAccount? get currentAccount;

  Future<AuthAccount> createAccount({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthAccount> signIn({required String email, required String password});

  Future<AuthAccount?> signInWithGoogle();

  Future<void> requestPhoneVerification({
    required String phoneNumber,
    required bool linkToCurrentAccount,
    required PhoneVerificationCallbacks callbacks,
  });

  Future<AuthAccount> confirmPhoneVerification(String smsCode);

  void cancelPhoneVerification();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

class FirebaseAuthenticationService implements AuthenticationService {
  static final _googleSignIn = GoogleSignIn.instance;
  static final _googleSignInInitialization = _googleSignIn.initialize();

  FirebaseAuthenticationService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  String? _phoneVerificationId;
  int? _phoneResendingToken;
  String? _pendingPhoneNumber;
  bool _pendingPhoneLinkToCurrentAccount = false;
  int _phoneVerificationAttempt = 0;

  @override
  AuthAccount? get currentAccount {
    final user = _auth.currentUser;
    return user == null ? null : _toAccount(user);
  }

  @override
  Future<AuthAccount> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(
          'Аккаунт создан, но не удалось получить данные профиля.',
        );
      }

      await user.updateDisplayName(name);
      await user.reload();
      final refreshedUser = _auth.currentUser ?? user;
      await _ensureUserProfile(
        refreshedUser,
        fallbackEmail: email,
        fallbackName: name,
      );
      return _toAccount(refreshedUser);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    }
  }

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Не удалось получить данные аккаунта.');
      }
      await _ensureUserProfile(
        user,
        fallbackEmail: email,
        fallbackName: email.split('@').first,
      );
      return _toAccount(user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    }
  }

  @override
  Future<AuthAccount?> signInWithGoogle() async {
    try {
      await _googleSignInInitialization;
      final googleUser = await _googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure('Не удалось получить токен Google.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure('Не удалось получить данные аккаунта.');
      }

      await _ensureUserProfile(
        user,
        fallbackEmail: googleUser.email,
        fallbackName:
            googleUser.displayName ?? googleUser.email.split('@').first,
      );
      return _toAccount(user);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw AuthFailure(_messageForGoogleCode(error.code));
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    }
  }

  @override
  Future<void> requestPhoneVerification({
    required String phoneNumber,
    required bool linkToCurrentAccount,
    required PhoneVerificationCallbacks callbacks,
  }) async {
    final normalizedPhoneNumber = phoneNumber.trim();
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(normalizedPhoneNumber)) {
      throw const AuthFailure(
        'Введи номер в международном формате, например +79991234567.',
      );
    }

    final attempt = ++_phoneVerificationAttempt;
    final isResendingSameRequest =
        _pendingPhoneNumber == normalizedPhoneNumber &&
        _pendingPhoneLinkToCurrentAccount == linkToCurrentAccount;
    final resendingToken = isResendingSameRequest ? _phoneResendingToken : null;
    if (!isResendingSameRequest) {
      _phoneVerificationId = null;
      _phoneResendingToken = null;
    }
    _pendingPhoneNumber = normalizedPhoneNumber;
    _pendingPhoneLinkToCurrentAccount = linkToCurrentAccount;

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: normalizedPhoneNumber,
        forceResendingToken: resendingToken,
        verificationCompleted: (credential) async {
          if (attempt != _phoneVerificationAttempt) return;
          try {
            final account = await _completePhoneCredential(
              credential,
              linkToCurrentAccount: linkToCurrentAccount,
            );
            if (attempt == _phoneVerificationAttempt) {
              await callbacks.onVerified(account);
              cancelPhoneVerification();
            }
          } on AuthFailure catch (failure) {
            if (attempt == _phoneVerificationAttempt) {
              callbacks.onFailure(failure.message);
            }
          } on FirebaseAuthException catch (error) {
            if (attempt == _phoneVerificationAttempt) {
              callbacks.onFailure(_messageForCode(error.code));
            }
          } on FirebaseException catch (error) {
            if (attempt == _phoneVerificationAttempt) {
              callbacks.onFailure(_messageForCode(error.code));
            }
          }
        },
        verificationFailed: (error) {
          if (attempt == _phoneVerificationAttempt) {
            callbacks.onFailure(_messageForCode(error.code));
          }
        },
        codeSent: (verificationId, forceResendingToken) {
          if (attempt != _phoneVerificationAttempt) return;
          _phoneVerificationId = verificationId;
          _phoneResendingToken = forceResendingToken;
          callbacks.onCodeSent();
        },
        codeAutoRetrievalTimeout: (verificationId) {
          if (attempt != _phoneVerificationAttempt) return;
          _phoneVerificationId = verificationId;
          callbacks.onAutoRetrievalTimeout();
        },
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    }
  }

  @override
  Future<AuthAccount> confirmPhoneVerification(String smsCode) async {
    final verificationId = _phoneVerificationId;
    if (verificationId == null) {
      throw const AuthFailure(
        'Сначала запроси SMS-код для подтверждения номера.',
      );
    }
    if (smsCode.trim().isEmpty) {
      throw const AuthFailure('Введи код из SMS.');
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      final account = await _completePhoneCredential(
        credential,
        linkToCurrentAccount: _pendingPhoneLinkToCurrentAccount,
      );
      cancelPhoneVerification();
      return account;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    }
  }

  @override
  void cancelPhoneVerification() {
    _phoneVerificationAttempt++;
    _clearPendingPhoneVerification();
  }

  void _clearPendingPhoneVerification() {
    _phoneVerificationId = null;
    _phoneResendingToken = null;
    _pendingPhoneNumber = null;
    _pendingPhoneLinkToCurrentAccount = false;
  }

  Future<AuthAccount> _completePhoneCredential(
    PhoneAuthCredential credential, {
    required bool linkToCurrentAccount,
  }) async {
    final UserCredential userCredential;
    if (linkToCurrentAccount) {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw const AuthFailure('Для привязки номера сначала войди в аккаунт.');
      }
      userCredential = await currentUser.linkWithCredential(credential);
    } else {
      userCredential = await _auth.signInWithCredential(credential);
    }

    final user = userCredential.user;
    if (user == null) {
      throw const AuthFailure('Не удалось получить данные аккаунта.');
    }
    await user.reload();
    final refreshedUser = _auth.currentUser ?? user;
    await _ensureUserProfile(
      refreshedUser,
      fallbackEmail: refreshedUser.email ?? '',
      fallbackName:
          refreshedUser.displayName ??
          refreshedUser.phoneNumber?.replaceFirst(RegExp(r'^\+\d{1,3}'), '') ??
          'Ученик',
    );
    return _toAccount(refreshedUser);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    } on FirebaseException catch (error) {
      throw AuthFailure(_messageForCode(error.code));
    }
  }

  Future<void> _ensureUserProfile(
    User user, {
    required String fallbackEmail,
    required String fallbackName,
  }) async {
    final reference = _firestore.collection('users').doc(user.uid);
    final snapshot = await reference.get();
    final existing = snapshot.data();
    await reference.set({
      'uid': user.uid,
      'email': user.email ?? fallbackEmail,
      'displayName': user.displayName ?? fallbackName,
      if (existing == null || existing['createdAt'] == null)
        'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  AuthAccount _toAccount(User user) {
    return AuthAccount(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      phoneNumber: user.phoneNumber,
    );
  }

  String _messageForCode(String code) {
    return switch (code) {
      'email-already-in-use' =>
        'Эта почта уже зарегистрирована. Попробуй войти.',
      'invalid-email' => 'Проверь адрес электронной почты.',
      'weak-password' =>
        'Пароль слишком простой. Используй не менее 6 символов.',
      'user-not-found' => 'Аккаунт с такой почтой не найден.',
      'wrong-password' || 'invalid-credential' =>
        'Неверная почта или пароль. Проверь данные и попробуй ещё раз.',
      'user-disabled' => 'Этот аккаунт отключён. Обратись в поддержку.',
      'too-many-requests' => 'Слишком много запросов или превышен лимит SMS. Подожди и попробуй снова.',
      'quota-exceeded' => 'Превышен лимит отправки SMS. Попробуй позже или проверь лимиты Firebase.',
      'sms-quota-exceeded' => 'Превышен лимит отправки SMS. Попробуй позже или проверь лимиты Firebase.',
      'invalid-phone-number' =>
        'Проверь номер: нужен международный формат, например +79991234567.',
      'invalid-verification-code' =>
        'Неверный код подтверждения. Проверь SMS и попробуй снова.',
      'session-expired' => 'Срок действия кода истёк. Запроси SMS ещё раз.',
      'credential-already-in-use' ||
      'account-exists-with-different-credential' => 'Этот номер уже привязан к другому аккаунту. Войди в него, чтобы сохранить общий прогресс.',
      'provider-already-linked' =>
        'Номер телефона уже привязан к этому аккаунту.',
      'network-request-failed' =>
        'Нет соединения с интернетом. Проверь сеть и попробуй снова.',
      'operation-not-allowed' =>
        'Этот способ входа не включён в настройках Firebase.',
      'permission-denied' => 'Firestore запретил доступ. Проверьте опубликованные правила безопасности.',
      'unavailable' =>
        'Firestore временно недоступен. Проверьте интернет и попробуйте снова.',
      _ => 'Не удалось выполнить действие с аккаунтом. Попробуй ещё раз.',
    };
  }

  String _messageForGoogleCode(GoogleSignInExceptionCode code) {
    return switch (code) {
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        'Вход через Google не настроен. Проверьте конфигурацию Firebase.',
      _ => 'Не удалось войти через Google. Попробуй ещё раз.',
    };
  }
}
