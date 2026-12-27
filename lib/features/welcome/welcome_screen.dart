import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    required this.onRegister,
    required this.onLogin,
    required this.onGuest,
    super.key,
  });

  final VoidCallback onRegister;
  final VoidCallback onLogin;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.paper,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.softSurface,
              colors.paper,
              Color.lerp(colors.paper, colors.softGreen, .55)!,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.green,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            Icons.terminal_rounded,
                            color: colors.ink,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Text(
                          'кодовый сад',
                          style: TextStyle(
                            color: colors.ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: onLogin,
                          child: Text(
                            'Войти',
                            style: TextStyle(
                              color: colors.deepGreen,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 52),
                    Text(
                      'Программирование\nначинается с\nодной команды.',
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 38,
                        height: 1.13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Учись Python с самого начала. Простые объяснения, маленькие задания и никакой спешки.',
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 17,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(21),
                      decoration: BoxDecoration(
                        color: colors.codeSurface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: colors.codeText.withValues(alpha: .14),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ТВОЙ ПЕРВЫЙ КОД',
                            style: TextStyle(
                              color: colors.codeText.withValues(alpha: .8),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: .7,
                            ),
                          ),
                          SizedBox(height: 17),
                          Text(
                            'print("Привет!")',
                            style: TextStyle(
                              color: colors.green,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'monospace',
                            ),
                          ),
                          SizedBox(height: 17),
                          Row(
                            children: [
                              Icon(
                                Icons.play_circle_fill_rounded,
                                color: colors.green,
                                size: 22,
                              ),
                              SizedBox(width: 9),
                              Text(
                                'Привет!',
                                style: TextStyle(
                                  color: colors.codeText,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: FilledButton(
                        key: const Key('welcome-register'),
                        onPressed: onRegister,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.green,
                          foregroundColor: colors.ink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Начать обучение',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: onGuest,
                        icon: Icon(
                          Icons.person_outline_rounded,
                          color: colors.deepGreen,
                        ),
                        label: Text(
                          'Продолжить как гость',
                          style: TextStyle(
                            color: colors.deepGreen,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
