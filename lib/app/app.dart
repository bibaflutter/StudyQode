import 'package:material_ui/material_ui.dart';

import '../core/app_colors.dart';
import '../core/authentication_service.dart';
import '../core/auth_mode.dart';
import '../data/firestore_progress_store.dart';
import '../data/local_settings_store.dart';
import '../features/auth/auth_screen.dart';
import '../features/learning/learning_shell.dart';
import '../features/welcome/welcome_screen.dart';

class CodeGardenApp extends StatefulWidget {
  const CodeGardenApp({this.authService, this.cloudProgressStore, super.key});

  final AuthenticationService? authService;
  final CloudProgressStore? cloudProgressStore;

  @override
  State<CodeGardenApp> createState() => _CodeGardenAppState();
}

class _CodeGardenAppState extends State<CodeGardenApp> {
  static const _settingsStore = LocalSettingsStore();

  ThemeMode _themeMode = ThemeMode.light;
  bool _isThemeLoaded = false;
  Object? _themeLoadError;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    try {
      final mode = await _settingsStore.loadThemeMode();
      if (!mounted) return;
      setState(() {
        _themeMode = mode;
        _themeLoadError = null;
        _isThemeLoaded = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _themeLoadError = error;
        _isThemeLoaded = true;
      });
    }
  }

  Future<bool> _saveThemeMode(ThemeMode mode) async {
    final previousMode = _themeMode;
    if (mode == previousMode) return true;
    setState(() => _themeMode = mode);
    try {
      final saved = await _settingsStore.saveThemeMode(mode);
      if (!saved && mounted) setState(() => _themeMode = previousMode);
      return saved;
    } catch (_) {
      if (mounted) setState(() => _themeMode = previousMode);
      rethrow;
    }
  }

  ThemeData _buildTheme(AppColors colors, Brightness brightness) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: colors.deepGreen,
          brightness: brightness,
          surface: colors.paper,
        ).copyWith(
          primary: colors.deepGreen,
          onPrimary: brightness == Brightness.dark
              ? colors.paper
              : Colors.white,
          onSurface: colors.ink,
          error: colors.error,
          onError: colors.paper,
          outline: colors.outline,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.paper,
      colorScheme: colorScheme,
      extensions: [colors],
      fontFamily: 'Roboto',
      dividerColor: colors.outline,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 17, height: 1.5),
        bodyMedium: TextStyle(fontSize: 16, height: 1.5),
        bodySmall: TextStyle(fontSize: 14, height: 1.45),
        labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.deepGreen,
        linearTrackColor: colors.softSurface,
        circularTrackColor: colors.softSurface,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.codeSurface,
        contentTextStyle: TextStyle(color: colors.codeText, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.deepGreen,
        selectionColor: colors.deepGreen.withValues(alpha: .25),
        selectionHandleColor: colors.deepGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isThemeLoaded) {
      return MaterialApp(
        theme: _buildTheme(AppColors.light, Brightness.light),
        home: Scaffold(
          backgroundColor: AppColors.light.paper,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.light.deepGreen),
          ),
        ),
      );
    }
    if (_themeLoadError != null) {
      return MaterialApp(
        theme: _buildTheme(AppColors.light, Brightness.light),
        themeAnimationDuration: const Duration(milliseconds: 280),
        themeAnimationCurve: Curves.easeInOutCubic,
        home: Scaffold(
          backgroundColor: AppColors.light.paper,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Не удалось загрузить настройки приложения.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _isThemeLoaded = false;
                        _themeLoadError = null;
                      });
                      _loadThemeMode();
                    },
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Кодовый сад',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(AppColors.light, Brightness.light),
      darkTheme: _buildTheme(AppColors.dark, Brightness.dark),
      themeMode: _themeMode,
      themeAnimationDuration: const Duration(milliseconds: 280),
      themeAnimationCurve: Curves.easeInOutCubic,
      home: AppFlow(
        authService: widget.authService ?? FirebaseAuthenticationService(),
        cloudProgressStore:
            widget.cloudProgressStore ?? FirestoreProgressStore(),
        themeMode: _themeMode,
        onThemeModeChanged: _saveThemeMode,
      ),
    );
  }
}

enum _AppStage { welcome, auth, learning }

class AppFlow extends StatefulWidget {
  const AppFlow({
    required this.authService,
    required this.cloudProgressStore,
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final AuthenticationService authService;
  final CloudProgressStore cloudProgressStore;
  final ThemeMode themeMode;
  final Future<bool> Function(ThemeMode mode) onThemeModeChanged;

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  late _AppStage _stage;
  AuthMode _authMode = AuthMode.register;
  int _selectedTab = 0;
  String _userName = '';
  String _userEmail = '';
  String? _userPhoneNumber;
  String _userId = '';
  bool _isGuest = false;

  @override
  void initState() {
    super.initState();
    final account = widget.authService.currentAccount;
    if (account == null) {
      _stage = _AppStage.welcome;
    } else {
      _stage = _AppStage.learning;
      _setAccount(account, fallbackName: account.email.split('@').first);
    }
  }

  void _setAccount(AuthAccount account, {required String fallbackName}) {
    final name = account.displayName?.trim();
    final email = account.email.trim().isEmpty
        ? _userEmail
        : account.email.trim().toLowerCase();
    _userName = name == null || name.isEmpty ? fallbackName : name;
    _userEmail = email;
    _userPhoneNumber = account.phoneNumber;
    _userId = account.uid;
    _isGuest = false;
    _selectedTab = 0;
  }

  void _openAuth(AuthMode mode) {
    setState(() {
      _authMode = mode;
      _stage = _AppStage.auth;
    });
  }

  Future<String?> _authenticate(
    String name,
    String email,
    String password,
  ) async {
    try {
      final account = _authMode == AuthMode.register
          ? await widget.authService.createAccount(
              name: name,
              email: email,
              password: password,
            )
          : await widget.authService.signIn(email: email, password: password);
      setState(() {
        _setAccount(account, fallbackName: name);
        _stage = _AppStage.learning;
      });
      return null;
    } on AuthFailure catch (failure) {
      return failure.message;
    }
  }

  Future<String?> _authenticateWithGoogle() async {
    try {
      final account = await widget.authService.signInWithGoogle();
      if (account == null || !mounted) return null;
      setState(() {
        _setAccount(account, fallbackName: account.email.split('@').first);
        _stage = _AppStage.learning;
      });
      return null;
    } on AuthFailure catch (failure) {
      return failure.message;
    }
  }

  Future<void> _requestPhoneVerification(
    String phoneNumber,
    PhoneVerificationCallbacks callbacks, {
    required bool linkToCurrentAccount,
  }) {
    return widget.authService.requestPhoneVerification(
      phoneNumber: phoneNumber,
      linkToCurrentAccount: linkToCurrentAccount,
      callbacks: callbacks,
    );
  }

  Future<AuthAccount> _confirmPhoneVerification(String smsCode) {
    return widget.authService.confirmPhoneVerification(smsCode);
  }

  Future<void> _phoneAccountVerified(AuthAccount account) async {
    if (!mounted) return;
    setState(() {
      final selectedTab = _selectedTab;
      final isLinkingFromLearning = _stage == _AppStage.learning;
      _setAccount(
        account,
        fallbackName: account.email.split('@').first.isNotEmpty
            ? account.email.split('@').first
            : account.phoneNumber ?? 'Ученик',
      );
      if (_stage == _AppStage.auth) _stage = _AppStage.learning;
      if (isLinkingFromLearning) _selectedTab = selectedTab;
    });
  }

  void _cancelPhoneVerification() {
    widget.authService.cancelPhoneVerification();
  }

  Future<String?> _sendPasswordReset(String email) async {
    try {
      await widget.authService.sendPasswordResetEmail(email);
      return null;
    } on AuthFailure catch (failure) {
      return failure.message;
    }
  }

  void _enterAsGuest() {
    setState(() {
      _userName = 'Гость';
      _userEmail = '';
      _userId = 'guest-local';
      _isGuest = true;
      _selectedTab = 0;
      _stage = _AppStage.learning;
    });
  }

  Future<String?> _signOut() async {
    try {
      await widget.authService.signOut();
      if (!mounted) return null;
      setState(() {
        _stage = _AppStage.auth;
        _authMode = AuthMode.login;
        _selectedTab = 0;
      });
      return null;
    } on AuthFailure catch (failure) {
      return failure.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case _AppStage.welcome:
        return WelcomeScreen(
          onRegister: () => _openAuth(AuthMode.register),
          onLogin: () => _openAuth(AuthMode.login),
          onGuest: _enterAsGuest,
        );
      case _AppStage.auth:
        return AuthScreen(
          mode: _authMode,
          onModeChanged: (mode) => setState(() => _authMode = mode),
          onBack: () => setState(() => _stage = _AppStage.welcome),
          onSubmit: _authenticate,
          onGoogleSignIn: _authenticateWithGoogle,
          onPhoneVerificationRequested: (phoneNumber, callbacks) =>
              _requestPhoneVerification(
                phoneNumber,
                callbacks,
                linkToCurrentAccount: false,
              ),
          onPhoneCodeConfirmed: _confirmPhoneVerification,
          onPhoneVerified: _phoneAccountVerified,
          onPhoneVerificationCancelled: _cancelPhoneVerification,
          onResetPassword: _sendPasswordReset,
          onGuest: _enterAsGuest,
        );
      case _AppStage.learning:
        return LearningShell(
          userName: _userName,
          userEmail: _userEmail,
          userPhoneNumber: _userPhoneNumber,
          userId: _userId,
          onPhoneLinkRequested: (phoneNumber, callbacks) =>
              _requestPhoneVerification(
                phoneNumber,
                callbacks,
                linkToCurrentAccount: true,
              ),
          onPhoneCodeConfirmed: _confirmPhoneVerification,
          onPhoneVerified: _phoneAccountVerified,
          onPhoneVerificationCancelled: _cancelPhoneVerification,
          cloudProgressStore: widget.cloudProgressStore,
          isGuest: _isGuest,
          selectedTab: _selectedTab,
          themeMode: widget.themeMode,
          onThemeModeChanged: widget.onThemeModeChanged,
          onTabSelected: (index) => setState(() => _selectedTab = index),
          onSignOut: _signOut,
        );
    }
  }
}
