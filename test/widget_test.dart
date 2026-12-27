import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/app/app.dart';
import 'package:app/core/app_colors.dart';
import 'package:app/core/authentication_service.dart';
import 'package:app/core/learning_progress.dart';
import 'package:app/core/programming_courses.dart';
import 'package:app/data/local_progress_store.dart';
import 'package:app/data/local_settings_store.dart';
import 'package:app/data/firestore_progress_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('a new learner sees zero progress and can complete a lesson', (
    WidgetTester tester,
  ) async {
    const legacyProgress = LearningProgress(
      displayName: 'Алекс',
      completedLessonIds: {'legacy-lesson'},
    );
    await const LocalProgressStore().save('alex@example.com', legacyProgress);
    final cloudProgressStore = _TestCloudProgressStore();
    await tester.pumpWidget(_testApp(cloudProgressStore: cloudProgressStore));
    await tester.pumpAndSettle();

    expect(
      find.text('Программирование\nначинается с\nодной команды.'),
      findsOneWidget,
    );
    final registerButton = find.byKey(const Key('welcome-register'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('auth-name')), 'Алекс');
    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'alex@example.com',
    );
    await tester.enterText(find.byKey(const Key('auth-password')), 'secret1');
    final submitButton = find.byKey(const Key('auth-submit'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Привет, Алекс 👋'), findsOneWidget);

    await tester.tap(find.text('Теория').last);
    await tester.pumpAndSettle();
    expect(find.text('Показываем слова'), findsOneWidget);

    await tester.tap(find.text('Показываем слова'));
    await tester.pumpAndSettle();
    final completeLessonButton = find.text('Отметить урок пройденным');
    await tester.ensureVisible(completeLessonButton);
    await tester.tap(completeLessonButton);
    await tester.pumpAndSettle();

    final progress = cloudProgressStore.progressByUid['test-uid']!;
    expect(progress.completedLessonIds, contains('print'));
    expect(progress.completedLessonIds, contains('legacy-lesson'));
  });

  testWidgets('a guest can enter without filling the registration form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    final guestButton = find.text('Продолжить как гость');
    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    expect(find.text('Привет, Гость 👋'), findsOneWidget);
    final progress = await const LocalProgressStore().load(
      'guest-local',
      initialDisplayName: 'Гость',
    );
    expect(progress.completedLessonIds, isEmpty);
    expect(progress.completedPracticeIds, isEmpty);
  });

  testWidgets('a learner can open the AI tab and start a conversation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    final guestButton = find.text('Продолжить как гость');
    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    final assistantButton = find.byKey(const Key('open-ai-assistant'));
    await tester.ensureVisible(assistantButton);
    await tester.tap(assistantButton);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationDestination), findsNWidgets(6));
    expect(find.text('ИИ-наставник'), findsOneWidget);
    expect(
      find.byKey(const Key('ai-assistant-connection-status')),
      findsOneWidget,
    );
    final startChatButton = find.byKey(
      const Key('ai-assistant-start-first-chat'),
    );
    await tester.ensureVisible(startChatButton);
    await tester.tap(startChatButton);
    await tester.pumpAndSettle();

    final input = tester.widget<TextField>(
      find.byKey(const Key('ai-assistant-input')),
    );
    expect(input.enabled, isTrue);

    await tester.tap(find.byTooltip('История переписок'));
    await tester.pumpAndSettle();
    expect(find.text('Новый диалог'), findsOneWidget);
    await tester.tap(find.text('Новый диалог'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ai-assistant-input')), findsOneWidget);
  });

  testWidgets('a saved dark theme is applied to the welcome screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'dark'});
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppColors.dark.paper);
    expect(
      Theme.of(
        tester.element(
          find.text('Программирование\nначинается с\nодной команды.'),
        ),
      ).colorScheme.error,
      AppColors.dark.error,
    );
  });

  testWidgets('practice accepts Cyrillic and saves a correct answer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    final guestButton = find.text('Продолжить как гость');
    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Практика').last);
    await tester.pumpAndSettle();
    final firstTask = find.text('Поздоровайся с экраном');
    await tester.ensureVisible(firstTask);
    await tester.tap(firstTask);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('practice-editor')),
      "print ( 'ПРИВЕТ, МИР!' )",
    );
    final checkButton = find.text('Проверить ответ');
    await tester.ensureVisible(checkButton);
    await tester.tap(checkButton);
    await tester.pumpAndSettle();

    expect(find.text('Верно! Задание выполнено и сохранено.'), findsOneWidget);
    final progress = await const LocalProgressStore().load(
      'guest-local',
      initialDisplayName: 'Гость',
    );
    expect(progress.completedPracticeIds, contains('print'));
  });

  testWidgets('Java lessons and the general quiz are available', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    final guestButton = find.text('Продолжить как гость');
    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byType(DropdownButtonFormField<ProgrammingLanguage>).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Java').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Теория').last);
    await tester.pumpAndSettle();
    expect(find.text('Теория Java'), findsOneWidget);
    expect(find.text('Показываем сообщение'), findsOneWidget);

    await tester.tap(find.text('Практика').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Поздоровайся с экраном').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('practice-editor')),
      "System.out.println('Привет, мир!');",
    );
    await tester.tap(find.text('Проверить ответ'));
    await tester.pumpAndSettle();
    expect(find.text('Верно! Задание выполнено и сохранено.'), findsOneWidget);

    final progress = await const LocalProgressStore().load(
      'guest-local',
      initialDisplayName: 'Гость',
    );
    expect(progress.completedPracticeIds, contains('java-output'));

    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Квиз').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<bool>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Общий квиз по всем языкам').last);
    await tester.pumpAndSettle();

    expect(find.text('ОБЩИЙ КВИЗ ПО ВСЕМ ЯЗЫКАМ'), findsOneWidget);
    expect(find.text('ВОПРОС 1 ИЗ 23'), findsOneWidget);
  });

  testWidgets('login, password reset and sign out use the auth flow', (
    WidgetTester tester,
  ) async {
    final authService = _TestAuthenticationService();
    await tester.pumpWidget(_testApp(authService: authService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Войти').first);
    await tester.pumpAndSettle();
    expect(find.text('С возвращением!'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('auth-email')), 'invalid');
    await tester.tap(find.byKey(const Key('auth-reset-password')));
    await tester.pumpAndSettle();
    expect(find.text('Проверь адрес электронной почты'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('auth-email')),
      '  ALEX@example.com  ',
    );
    await tester.tap(find.byKey(const Key('auth-reset-password')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Если аккаунт с этой почтой существует, мы отправили письмо для сброса пароля.',
      ),
      findsOneWidget,
    );
    expect(authService.lastResetEmail, 'alex@example.com');

    await tester.enterText(find.byKey(const Key('auth-password')), 'secret1');
    expect(find.text('С возвращением!'), findsOneWidget);
    expect(find.byKey(const Key('auth-submit')), findsOneWidget);
    final loginButton = find.byKey(const Key('auth-submit'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Привет, Алекс 👋'), findsOneWidget);

    await tester.tap(find.text('Настройки').last);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();

    final signOutButton = find.text('Выйти');
    await tester.ensureVisible(signOutButton);
    await tester.tap(signOutButton);
    await tester.pumpAndSettle();
    expect(find.text('С возвращением!'), findsOneWidget);
    expect(find.byKey(const Key('auth-email')), findsOneWidget);
    expect(authService.currentAccount, isNull);
  });

  testWidgets('Google sign-in cancellation is quiet and success uses its UID', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final authService = _TestAuthenticationService();
    final cloudProgressStore = _TestCloudProgressStore();
    await tester.pumpWidget(
      _testApp(
        authService: authService,
        cloudProgressStore: cloudProgressStore,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Войти').first);
    await tester.pumpAndSettle();

    final googleButton = find.byKey(const Key('auth-google-sign-in'));
    await tester.ensureVisible(googleButton);
    await tester.tap(googleButton);
    await tester.pumpAndSettle();
    expect(authService.googleSignInAttempts, 1);
    expect(find.byKey(const Key('auth-email')), findsOneWidget);
    expect(find.text('Не удалось войти через Google.'), findsNothing);

    authService.googleAccount = const AuthAccount(
      uid: 'google-uid',
      email: 'google@example.com',
      displayName: 'Google Learner',
    );
    await tester.tap(googleButton);
    await tester.pumpAndSettle();

    expect(find.text('Привет, Google Learner 👋'), findsOneWidget);
    expect(cloudProgressStore.loadedUids, contains('google-uid'));
  });

  testWidgets('phone sign-in can be cancelled, resent and confirmed by UID', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final authService = _TestAuthenticationService()
      ..phoneAccount = const AuthAccount(
        uid: 'phone-uid',
        email: '',
        displayName: 'Phone Learner',
        phoneNumber: '+14155552671',
      );
    final cloudProgressStore = _TestCloudProgressStore();
    await tester.pumpWidget(
      _testApp(
        authService: authService,
        cloudProgressStore: cloudProgressStore,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти').first);
    await tester.pumpAndSettle();

    final openPhoneButton = find.byKey(const Key('auth-phone-open'));
    await tester.ensureVisible(openPhoneButton);
    await tester.tap(openPhoneButton);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('auth-phone')), '+14155552671');

    final cancelButton = find.byKey(const Key('auth-phone-cancel'));
    await tester.ensureVisible(cancelButton);
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-phone-sms-code')), findsNothing);
    expect(authService.phoneCancellationCount, 1);

    await tester.ensureVisible(openPhoneButton);
    await tester.tap(openPhoneButton);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('auth-phone')), '+14155552671');
    final sendCodeButton = find.byKey(const Key('auth-phone-send-code'));
    await tester.ensureVisible(sendCodeButton);
    await tester.tap(sendCodeButton);
    await tester.pumpAndSettle();
    expect(authService.phoneRequestCount, 1);
    expect(authService.lastPhoneNumber, '+14155552671');
    expect(authService.lastPhoneLinkMode, isFalse);

    await tester.tap(sendCodeButton);
    await tester.pumpAndSettle();
    expect(authService.phoneRequestCount, 2);

    await tester.enterText(
      find.byKey(const Key('auth-phone-sms-code')),
      'test-code',
    );
    final confirmButton = find.byKey(const Key('auth-phone-confirm-code'));
    await tester.ensureVisible(confirmButton);
    authService.phoneConfirmationError =
        'Неверный код подтверждения. Проверь SMS и попробуй снова.';
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Неверный код подтверждения. Проверь SMS и попробуй снова.'),
      findsOneWidget,
    );

    authService.phoneConfirmationError = null;
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(find.text('Привет, Phone Learner 👋'), findsOneWidget);
    expect(cloudProgressStore.loadedUids, contains('phone-uid'));
  });

  testWidgets('settings links the verified phone to the existing UID', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final authService = _TestAuthenticationService()
      .._account = const AuthAccount(
        uid: 'email-uid',
        email: 'alex@example.com',
        displayName: 'Алекс',
      )
      ..phoneAccount = const AuthAccount(
        uid: 'email-uid',
        email: 'alex@example.com',
        displayName: 'Алекс',
        phoneNumber: '+14155552671',
      );
    await tester.pumpWidget(_testApp(authService: authService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Настройки').last);
    await tester.pumpAndSettle();
    final phoneSection = find.byKey(const Key('settings-phone-link'));
    await tester.ensureVisible(phoneSection);
    await tester.enterText(
      find.byKey(const Key('settings-phone')),
      '+14155552671',
    );
    final sendCodeButton = find.byKey(const Key('settings-phone-send-code'));
    await tester.ensureVisible(sendCodeButton);
    await tester.tap(sendCodeButton);
    await tester.pumpAndSettle();
    expect(authService.lastPhoneLinkMode, isTrue);

    await tester.enterText(
      find.byKey(const Key('settings-phone-sms-code')),
      'test-code',
    );
    final confirmButton = find.byKey(const Key('settings-phone-confirm-code'));
    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(authService.currentAccount!.uid, 'email-uid');
    expect(find.text('Подтверждён: +14155552671'), findsOneWidget);
  });

  testWidgets('phone auto-verification enters the account without SMS input', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final authService = _TestAuthenticationService()
      ..autoVerifyPhone = true
      ..phoneAccount = const AuthAccount(
        uid: 'auto-phone-uid',
        email: '',
        displayName: 'Auto Learner',
        phoneNumber: '+14155552671',
      );
    final cloudProgressStore = _TestCloudProgressStore();
    await tester.pumpWidget(
      _testApp(
        authService: authService,
        cloudProgressStore: cloudProgressStore,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти').first);
    await tester.pumpAndSettle();
    final openPhoneButton = find.byKey(const Key('auth-phone-open'));
    await tester.ensureVisible(openPhoneButton);
    await tester.tap(openPhoneButton);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('auth-phone')), '+14155552671');
    final sendCodeButton = find.byKey(const Key('auth-phone-send-code'));
    await tester.ensureVisible(sendCodeButton);
    await tester.tap(sendCodeButton);
    await tester.pumpAndSettle();

    expect(find.text('Привет, Auto Learner 👋'), findsOneWidget);
    expect(cloudProgressStore.loadedUids, contains('auto-phone-uid'));
  });

  testWidgets('settings save profile name and persist the selected theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    final guestButton = find.text('Продолжить как гость');
    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Настройки').last);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).last, const Offset(0, -320));
    await tester.pumpAndSettle();
    final themeSwitch = find.byKey(const Key('dark-theme-switch'));
    await tester.ensureVisible(themeSwitch);
    await tester.tap(themeSwitch);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byKey(const Key('dark-theme-switch'))))
          .brightness,
      Brightness.dark,
    );
    expect(await const LocalSettingsStore().loadThemeMode(), ThemeMode.dark);

    final nameField = find.byKey(const Key('settings-name'));
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Саша');
    await tester.tap(find.byKey(const Key('save-profile-name')));
    await tester.pumpAndSettle();

    final progress = await const LocalProgressStore().load(
      'guest-local',
      initialDisplayName: 'Гость',
    );
    expect(progress.displayName, 'Саша');
  });
}

class _TestAuthenticationService implements AuthenticationService {
  AuthAccount? _account;
  String? lastResetEmail;
  AuthAccount? googleAccount;
  int googleSignInAttempts = 0;
  AuthAccount? phoneAccount;
  String? lastPhoneNumber;
  bool? lastPhoneLinkMode;
  int phoneRequestCount = 0;
  int phoneCancellationCount = 0;
  String? phoneConfirmationError;
  bool autoVerifyPhone = false;

  @override
  AuthAccount? get currentAccount => _account;

  @override
  Future<AuthAccount> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    return _account = AuthAccount(
      uid: 'test-uid',
      email: email,
      displayName: name,
    );
  }

  @override
  Future<AuthAccount> signIn({
    required String email,
    required String password,
  }) async {
    return _account = AuthAccount(
      uid: 'test-uid',
      email: email,
      displayName: 'Алекс',
    );
  }

  @override
  Future<AuthAccount?> signInWithGoogle() async {
    googleSignInAttempts++;
    final account = googleAccount;
    if (account != null) _account = account;
    return account;
  }

  @override
  Future<void> requestPhoneVerification({
    required String phoneNumber,
    required bool linkToCurrentAccount,
    required PhoneVerificationCallbacks callbacks,
  }) async {
    lastPhoneNumber = phoneNumber;
    lastPhoneLinkMode = linkToCurrentAccount;
    phoneRequestCount++;
    if (autoVerifyPhone) {
      final account = phoneAccount;
      if (account == null) {
        throw StateError('Test phone account is not configured.');
      }
      await callbacks.onVerified(account);
    } else {
      callbacks.onCodeSent();
    }
  }

  @override
  Future<AuthAccount> confirmPhoneVerification(String smsCode) async {
    final error = phoneConfirmationError;
    if (error != null) throw AuthFailure(error);
    final account =
        phoneAccount ??
        const AuthAccount(
          uid: 'phone-uid',
          email: '',
          displayName: 'Phone Learner',
          phoneNumber: '+14155552671',
        );
    _account = account;
    return account;
  }

  @override
  void cancelPhoneVerification() {
    phoneCancellationCount++;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    lastResetEmail = email;
  }

  @override
  Future<void> signOut() async {
    _account = null;
  }
}

Widget _testApp({
  _TestAuthenticationService? authService,
  _TestCloudProgressStore? cloudProgressStore,
}) {
  return CodeGardenApp(
    authService: authService ?? _TestAuthenticationService(),
    cloudProgressStore: cloudProgressStore ?? _TestCloudProgressStore(),
  );
}

class _TestCloudProgressStore implements CloudProgressStore {
  final Map<String, LearningProgress> progressByUid = {};
  final List<String> loadedUids = [];

  @override
  Future<LearningProgress?> load(String uid) async {
    loadedUids.add(uid);
    return progressByUid[uid];
  }

  @override
  Future<void> save(String uid, LearningProgress progress) async {
    progressByUid[uid] = progress;
  }
}
