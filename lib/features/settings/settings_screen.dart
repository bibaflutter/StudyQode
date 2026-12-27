import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

import '../../core/app_colors.dart';
import '../../core/authentication_service.dart';
import '../../data/local_settings_store.dart';
import '../../shared/ui_components.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhoneNumber,
    required this.isGuest,
    required this.avatarPath,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onAvatarChanged,
    required this.onNameChanged,
    required this.onSignOut,
    required this.onPhoneVerificationRequested,
    required this.onPhoneCodeConfirmed,
    required this.onPhoneVerified,
    required this.onPhoneVerificationCancelled,
    super.key,
  });

  final String userId;
  final String userName;
  final String userEmail;
  final String? userPhoneNumber;
  final bool isGuest;
  final String? avatarPath;
  final ThemeMode themeMode;
  final Future<bool> Function(ThemeMode mode) onThemeModeChanged;
  final ValueChanged<String?> onAvatarChanged;
  final Future<bool> Function(String name) onNameChanged;
  final Future<String?> Function() onSignOut;
  final Future<void> Function(
    String phoneNumber,
    PhoneVerificationCallbacks callbacks,
  )
  onPhoneVerificationRequested;
  final Future<AuthAccount> Function(String smsCode) onPhoneCodeConfirmed;
  final Future<void> Function(AuthAccount account) onPhoneVerified;
  final VoidCallback onPhoneVerificationCancelled;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _settingsStore = LocalSettingsStore();

  late final TextEditingController _nameController;
  final _phoneController = TextEditingController();
  final _smsCodeController = TextEditingController();
  bool _isSavingName = false;
  bool _isChangingAvatar = false;
  bool _isChangingTheme = false;
  bool _isSigningOut = false;
  bool _isSendingPhoneCode = false;
  bool _isConfirmingPhoneCode = false;
  bool _phoneCodeSent = false;
  String? _phoneError;

  bool get _hasPhoneNumber =>
      widget.userPhoneNumber != null && widget.userPhoneNumber!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userName);
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userName != widget.userName &&
        _nameController.text == oldWidget.userName) {
      _nameController.text = widget.userName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _smsCodeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Имя не должно быть пустым.');
      return;
    }
    if (name == widget.userName) return;

    setState(() => _isSavingName = true);
    try {
      final saved = await widget.onNameChanged(name);
      if (!mounted) return;
      setState(() => _isSavingName = false);
      _showMessage(
        saved ? 'Имя профиля сохранено.' : 'Не удалось сохранить имя.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSavingName = false);
      _showMessage('Не удалось сохранить имя: $error');
    }
  }

  Future<void> _changeAvatar() async {
    setState(() => _isChangingAvatar = true);
    try {
      final path = await _settingsStore.pickAndSaveAvatar(widget.userId);
      if (!mounted) return;
      if (path != null) widget.onAvatarChanged(path);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось изменить фото: $error');
    } finally {
      if (mounted) setState(() => _isChangingAvatar = false);
    }
  }

  Future<void> _removeAvatar() async {
    setState(() => _isChangingAvatar = true);
    try {
      final removed = await _settingsStore.removeAvatar(widget.userId);
      if (!mounted) return;
      if (!removed) {
        _showMessage('Не удалось удалить фото профиля.');
        return;
      }
      widget.onAvatarChanged(null);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось удалить фото: $error');
    } finally {
      if (mounted) setState(() => _isChangingAvatar = false);
    }
  }

  Future<void> _changeTheme(bool isDark) async {
    setState(() => _isChangingTheme = true);
    try {
      final saved = await widget.onThemeModeChanged(
        isDark ? ThemeMode.dark : ThemeMode.light,
      );
      if (!mounted) return;
      if (!saved) _showMessage('Не удалось сохранить настройку темы.');
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось изменить тему: $error');
    } finally {
      if (mounted) setState(() => _isChangingTheme = false);
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    try {
      final error = await widget.onSignOut();
      if (mounted && error != null) _showMessage(error);
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  Future<void> _requestPhoneCode() async {
    if (_isSendingPhoneCode || _isConfirmingPhoneCode) return;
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
      _isSendingPhoneCode = true;
      _phoneError = null;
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
            });
            _showMessage('Код отправлен по SMS.');
          },
          onVerified: (account) async {
            await widget.onPhoneVerified(account);
            _phoneController.clear();
            _smsCodeController.clear();
            if (mounted) _showMessage('Номер телефона привязан.');
          },
          onFailure: _showMessage,
          onAutoRetrievalTimeout: () {
            if (mounted) {
              _showMessage(
                'Авто-подтверждение завершено. Введи код из SMS вручную.',
              );
            }
          },
        ),
      );
    } on AuthFailure catch (failure) {
      if (mounted) _showMessage(failure.message);
    } finally {
      if (mounted) setState(() => _isSendingPhoneCode = false);
    }
  }

  Future<void> _confirmPhoneCode() async {
    if (_isSendingPhoneCode || _isConfirmingPhoneCode) return;
    setState(() => _isConfirmingPhoneCode = true);
    try {
      final account = await widget.onPhoneCodeConfirmed(
        _smsCodeController.text.trim(),
      );
      _smsCodeController.clear();
      await widget.onPhoneVerified(account);
      if (mounted) _showMessage('Номер телефона привязан.');
    } on AuthFailure catch (failure) {
      if (mounted) _showMessage(failure.message);
    } finally {
      if (mounted) setState(() => _isConfirmingPhoneCode = false);
    }
  }

  void _cancelPhoneVerification() {
    widget.onPhoneVerificationCancelled();
    _phoneController.clear();
    _smsCodeController.clear();
    setState(() {
      _phoneCodeSent = false;
      _phoneError = null;
      _isSendingPhoneCode = false;
      _isConfirmingPhoneCode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 21, 22, 30),
        children: [
          const Eyebrow('ТВОЙ ПРОФИЛЬ И ПРИЛОЖЕНИЕ'),
          const SizedBox(height: 8),
          const PageTitle('Настройки'),
          const SizedBox(height: 21),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Avatar(size: 66, imagePath: widget.avatarPath),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.userName,
                            style: TextStyle(
                              color: colors.ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.isGuest
                                ? 'Гостевой профиль'
                                : widget.userEmail,
                            style: TextStyle(color: colors.muted, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    StatusTag(widget.isGuest ? 'ГОСТЬ' : 'FIREBASE'),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isChangingAvatar ? null : _changeAvatar,
                        icon: _isChangingAvatar
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.photo_library_outlined),
                        label: const Text('Выбрать фото'),
                      ),
                    ),
                    if (widget.avatarPath != null) ...[
                      const SizedBox(width: 9),
                      IconButton(
                        tooltip: 'Удалить фото',
                        onPressed: _isChangingAvatar ? null : _removeAvatar,
                        icon: const Icon(Icons.delete_outline_rounded),
                        color: colors.coral,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle('Имя профиля'),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('settings-name'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Как к тебе обращаться?',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _saveName(),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('save-profile-name'),
                    onPressed: _isSavingName ? null : _saveName,
                    child: Text(
                      _isSavingName ? 'Сохраняю...' : 'Сохранить имя',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          if (!widget.isGuest &&
              defaultTargetPlatform == TargetPlatform.android)
            Container(
              key: const Key('settings-phone-link'),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle('Номер телефона'),
                  const SizedBox(height: 8),
                  if (_hasPhoneNumber)
                    Text(
                      'Подтверждён: ${widget.userPhoneNumber}',
                      style: TextStyle(color: colors.muted),
                    )
                  else ...[
                    const Text(
                      'Привяжи подтверждённый номер к этому аккаунту, чтобы сохранить общий прогресс.',
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('settings-phone'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: '+79991234567',
                        border: OutlineInputBorder(),
                        errorMaxLines: 2,
                      ).copyWith(errorText: _phoneError),
                      onChanged: (_) {
                        if (_phoneError != null) {
                          setState(() => _phoneError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        key: const Key('settings-phone-send-code'),
                        onPressed: _isSendingPhoneCode || _isConfirmingPhoneCode
                            ? null
                            : _requestPhoneCode,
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
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('settings-phone-sms-code'),
                        controller: _smsCodeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Код из SMS',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('settings-phone-confirm-code'),
                          onPressed:
                              _isSendingPhoneCode || _isConfirmingPhoneCode
                              ? null
                              : _confirmPhoneCode,
                          child: Text(
                            _isConfirmingPhoneCode
                                ? 'Проверяю код...'
                                : 'Подтвердить номер',
                          ),
                        ),
                      ),
                      Center(
                        child: TextButton(
                          key: const Key('settings-phone-cancel'),
                          onPressed: _cancelPhoneVerification,
                          child: const Text('Отмена'),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          if (!widget.isGuest &&
              defaultTargetPlatform == TargetPlatform.android)
            const SizedBox(height: 17),
          Material(
            color: colors.card,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              key: const Key('dark-theme-switch'),
              value: widget.themeMode == ThemeMode.dark,
              onChanged: _isChangingTheme ? null : _changeTheme,
              secondary: Icon(
                widget.themeMode == ThemeMode.dark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: colors.deepGreen,
              ),
              title: Text(
                'Тёмная тема',
                style: TextStyle(
                  color: colors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                'Сохраняется на этом устройстве',
                style: TextStyle(color: colors.muted),
              ),
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: colors.softGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Учетная запись защищена Firebase. Фото, тема и учебный прогресс пока сохраняются на этом устройстве.',
              style: TextStyle(color: colors.ink, fontSize: 14, height: 1.45),
            ),
          ),
          const SizedBox(height: 19),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSigningOut ? null : _signOut,
              icon: _isSigningOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout_rounded),
              label: Text(
                _isSigningOut
                    ? 'Выхожу...'
                    : widget.isGuest
                    ? 'Завершить гостевой сеанс'
                    : 'Выйти',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.deepGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: colors.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
