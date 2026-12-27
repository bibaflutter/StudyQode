import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

import '../../core/app_colors.dart';
import '../../core/auth_mode.dart';
import '../../core/authentication_service.dart';
import '../../shared/ui_components.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    required this.mode,
    required this.onModeChanged,
    required this.onBack,
    required this.onSubmit,
    required this.onGoogleSignIn,
    required this.onPhoneVerificationRequested,
    required this.onPhoneCodeConfirmed,
    required this.onPhoneVerified,
    required this.onPhoneVerificationCancelled,
    required this.onResetPassword,
    required this.onGuest,
    super.key,
  });

  final AuthMode mode;
  final ValueChanged<AuthMode> onModeChanged;
  final VoidCallback onBack;
  final Future<String?> Function(String name, String email, String password)
  onSubmit;
  final Future<String?> Function() onGoogleSignIn;
  final Future<void> Function(
    String phoneNumber,
    PhoneVerificationCallbacks callbacks,
  )
  onPhoneVerificationRequested;
  final Future<AuthAccount> Function(String smsCode) onPhoneCodeConfirmed;
  final Future<void> Function(AuthAccount account) onPhoneVerified;
  final VoidCallback onPhoneVerificationCancelled;
  final Future<String?> Function(String email) onResetPassword;
  final VoidCallback onGuest;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _smsCodeController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _isSigningInWithGoogle = false;
  bool _isResettingPassword = false;
  bool _isPhoneFlow = false;
  bool _isSendingPhoneCode = false;
  bool _isConfirmingPhoneCode = false;
  bool _phoneCodeSent = false;
  String? _phoneError;
  String? _emailError;
  String? _statusMessage;
  bool _statusIsError = false;

  bool get _isRegister => widget.mode == AuthMode.register;
  bool get _isBusy =>
      _isSubmitting ||
      _isSigningInWithGoogle ||
      _isResettingPassword ||
      _isSendingPhoneCode ||
      _isConfirmingPhoneCode;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _smsCodeController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Проверь адрес электронной почты';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isBusy) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim().toLowerCase();
    final name = _isRegister
        ? _nameController.text.trim()
        : email.split('@').first;
    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
    });
    final message = await widget.onSubmit(
      name,
      email,
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _statusMessage = message;
      _statusIsError = message != null;
    });
  }

  Future<void> _resetPassword() async {
    if (_isBusy) return;
    final email = _emailController.text.trim().toLowerCase();
    final validationError = _validateEmail(email);
    if (validationError != null) {
      setState(() {
        _emailError = validationError;
        _statusMessage = null;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _emailError = null;
      _isResettingPassword = true;
      _statusMessage = null;
    });
    final error = await widget.onResetPassword(email);
    if (!mounted) return;
    setState(() {
      _isResettingPassword = false;
      _statusMessage = error ?? 'Если аккаунт с этой почтой существует, мы отправили письмо для сброса пароля.';
      _statusIsError = error != null;
    });
  }

  Future<void> _signInWithGoogle() async {
    if (_isBusy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSigningInWithGoogle = true;
      _statusMessage = null;
    });
    final message = await widget.onGoogleSignIn();
    if (!mounted) return;
    setState(() {
      _isSigningInWithGoogle = false;
      _statusMessage = message;
      _statusIsError = message != null;
    });
  }

  Future<void> _requestPhoneCode() async {
    if (_isBusy) return;
    final phoneNumber = _phoneController.text.trim();
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phoneNumber)) {
      setState(() {
        _phoneError =
            'Введи номер в международном формате, например +79991234567.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _phoneError = null;
      _isSendingPhoneCode = true;
      _statusMessage = null;
    });
    try {
      await widget.onPhoneVerificationRequested(
        phoneNumber,
        PhoneVerificationCallbacks(
          onCodeSent: () {
            if (!mounted) return;
            setState(() {
              _phoneCodeSent = true;
              _isSendingPhoneCode = false;
              _statusMessage = 'Код отправлен по SMS.';
              _statusIsError = false;
            });
          },
          onVerified: widget.onPhoneVerified,
          onFailure: (message) {
            if (!mounted) return;
            setState(() {
              _isSendingPhoneCode = false;
              _isConfirmingPhoneCode = false;
              _statusMessage = message;
              _statusIsError = true;
            });
          },
          onAutoRetrievalTimeout: () {
            if (!mounted) return;
            setState(() {
              _isSendingPhoneCode = false;
              _statusMessage =
                  'Авто-подтверждение завершено. Введи код из SMS вручную.';
              _statusIsError = false;
            });
          },
        ),
      );
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isSendingPhoneCode = false;
        _statusMessage = failure.message;
        _statusIsError = true;
      });
    }
    if (mounted && _isSendingPhoneCode) {
      setState(() => _isSendingPhoneCode = false);
    }
  }

  Future<void> _confirmPhoneCode() async {
    if (_isBusy) return;
    if (_smsCodeController.text.trim().isEmpty) {
      setState(() {
        _statusMessage = 'Введи код из SMS.';
        _statusIsError = true;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isConfirmingPhoneCode = true;
      _statusMessage = null;
    });
    try {
      final account = await widget.onPhoneCodeConfirmed(
        _smsCodeController.text.trim(),
      );
      _smsCodeController.clear();
      await widget.onPhoneVerified(account);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isConfirmingPhoneCode = false;
        _statusMessage = failure.message;
        _statusIsError = true;
      });
    }
  }

  void _openPhoneFlow() {
    setState(() {
      _isPhoneFlow = true;
      _phoneCodeSent = false;
      _phoneError = null;
      _statusMessage = null;
    });
  }

  void _cancelPhoneFlow() {
    widget.onPhoneVerificationCancelled();
    _phoneController.clear();
    _smsCodeController.clear();
    setState(() {
      _isPhoneFlow = false;
      _phoneCodeSent = false;
      _isSendingPhoneCode = false;
      _isConfirmingPhoneCode = false;
      _phoneError = null;
      _statusMessage = null;
    });
  }

  Widget _buildPhoneForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel('Номер телефона'),
        const SizedBox(height: 8),
        TextField(
          key: const Key('auth-phone'),
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            hintText: '+79991234567',
            border: OutlineInputBorder(),
            errorMaxLines: 2,
          ).copyWith(errorText: _phoneError),
          onChanged: (_) {
            if (_phoneError != null) setState(() => _phoneError = null);
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const Key('auth-phone-send-code'),
            onPressed: _isBusy ? null : _requestPhoneCode,
            child: Text(
              _isSendingPhoneCode
                  ? 'Отправляю SMS...'
                  : _phoneCodeSent
                  ? 'Отправить код ещё раз'
                  : 'Отправить код',
            ),
          ),
        ),
        if (_phoneCodeSent) ...[
          const SizedBox(height: 17),
          const _FieldLabel('Код из SMS'),
          const SizedBox(height: 8),
          TextField(
            key: const Key('auth-phone-sms-code'),
            controller: _smsCodeController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'Введи код подтверждения',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('auth-phone-confirm-code'),
              onPressed: _isBusy ? null : _confirmPhoneCode,
              child: Text(
                _isConfirmingPhoneCode ? 'Проверяю код...' : 'Подтвердить',
              ),
            ),
          ),
        ],
        Align(
          alignment: Alignment.center,
          child: TextButton(
            key: const Key('auth-phone-cancel'),
            onPressed: _isBusy ? null : _cancelPhoneFlow,
            child: const Text('Отмена'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: colors.card,
                      foregroundColor: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const BrandMark(),
                  const SizedBox(height: 22),
                  Text(
                    _isRegister ? 'Начнём с простого' : 'С возвращением!',
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isRegister
                        ? 'Создай аккаунт — и сделай первый шаг в программировании.'
                        : 'Войди, чтобы продолжить обучение.',
                    style: TextStyle(
                      color: colors.muted,
                      height: 1.45,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: colors.softSurface,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        _AuthTab(
                          label: 'Регистрация',
                          selected: _isRegister,
                          onTap: _isBusy
                              ? () {}
                              : () => widget.onModeChanged(AuthMode.register),
                        ),
                        _AuthTab(
                          label: 'Вход',
                          selected: !_isRegister,
                          onTap: _isBusy
                              ? () {}
                              : () => widget.onModeChanged(AuthMode.login),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (!_isPhoneFlow)
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_isRegister) ...[
                            const _FieldLabel('Как к тебе обращаться?'),
                            const SizedBox(height: 8),
                            TextFormField(
                              key: const Key('auth-name'),
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                context: context,
                                hint: 'Твоё имя',
                                icon: Icons.person_outline_rounded,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Напиши, как тебя зовут';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 17),
                          ],
                          const _FieldLabel('Электронная почта'),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const Key('auth-email'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: _inputDecoration(
                              context: context,
                              hint: 'name@example.com',
                              icon: Icons.mail_outline_rounded,
                            ).copyWith(errorText: _emailError),
                            validator: (value) {
                              return _validateEmail(value);
                            },
                            onChanged: (_) {
                              if (_emailError != null) {
                                setState(() => _emailError = null);
                              }
                            },
                          ),
                          const SizedBox(height: 17),
                          const _FieldLabel('Пароль'),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const Key('auth-password'),
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            decoration:
                                _inputDecoration(
                                  context: context,
                                  hint: 'Не менее 6 символов',
                                  icon: Icons.lock_outline_rounded,
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: colors.muted,
                                      size: 20,
                                    ),
                                  ),
                                ),
                            validator: (value) {
                              if ((value ?? '').length < 6) {
                                return 'Пароль должен содержать минимум 6 символов';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  if (_isPhoneFlow) _buildPhoneForm(),
                  if (!_isPhoneFlow && !_isRegister) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        key: const Key('auth-reset-password'),
                        onPressed: _isBusy ? null : _resetPassword,
                        child: Text(
                          _isResettingPassword
                              ? 'Отправляю письмо...'
                              : 'Забыли пароль?',
                        ),
                      ),
                    ),
                  ],
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 8),
                    FeedbackCard(
                      icon: _statusIsError
                          ? Icons.error_outline_rounded
                          : Icons.check_circle_outline_rounded,
                      text: _statusMessage!,
                      color: _statusIsError
                          ? colors.errorSurface
                          : colors.softGreen,
                      foregroundColor: _statusIsError
                          ? colors.error
                          : colors.deepGreen,
                    ),
                  ],
                  const SizedBox(height: 21),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: colors.warningSurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: colors.warning,
                          size: 18,
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Прогресс аккаунта синхронизируется через Firebase. Гостевой прогресс хранится на этом устройстве.',
                            style: TextStyle(
                              color: colors.warning,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 21),
                  if (!_isPhoneFlow)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        key: const Key('auth-submit'),
                        onPressed: _isBusy ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.deepGreen,
                          foregroundColor: colors.paper,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isSubmitting
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colors.paper,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text('Проверяю данные...'),
                                ],
                              )
                            : Text(
                                _isRegister
                                    ? 'Создать аккаунт'
                                    : 'Войти в аккаунт',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                      ),
                    ),
                  if (defaultTargetPlatform == TargetPlatform.android &&
                      !_isPhoneFlow) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton.icon(
                        key: const Key('auth-google-sign-in'),
                        onPressed: _isBusy ? null : _signInWithGoogle,
                        icon: _isSigningInWithGoogle
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.g_mobiledata_rounded),
                        label: Text(
                          _isSigningInWithGoogle
                              ? 'Вхожу через Google...'
                              : 'Продолжить с Google',
                        ),
                      ),
                    ),
                  ],
                  if (defaultTargetPlatform == TargetPlatform.android &&
                      !_isPhoneFlow)
                    Center(
                      child: TextButton.icon(
                        key: const Key('auth-phone-open'),
                        onPressed: _isBusy ? null : _openPhoneFlow,
                        icon: const Icon(Icons.phone_android_rounded),
                        label: const Text('Продолжить с телефоном'),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: _isBusy ? null : widget.onGuest,
                      icon: Icon(Icons.person_outline_rounded),
                      label: const Text(
                        'Продолжить как гость',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.deepGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Продолжая, ты соглашаешься с правилами обучения',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.muted.withValues(alpha: .85),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration({
  required BuildContext context,
  required String hint,
  required IconData icon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: context.appColors.muted, fontSize: 16),
    errorStyle: TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    prefixIcon: Icon(icon, color: context.appColors.muted, size: 20),
    filled: true,
    fillColor: context.appColors.card,
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: context.appColors.outline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: context.appColors.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: context.appColors.deepGreen, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.error,
        width: 1.4,
      ),
    ),
  );
}

class _AuthTab extends StatelessWidget {
  const _AuthTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? colors.card : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: colors.ink.withValues(alpha: .05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? colors.ink : colors.muted,
              fontSize: 15,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Text(
      label,
      style: TextStyle(
        color: colors.ink,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
