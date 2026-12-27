import 'package:material_ui/material_ui.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.muted,
    required this.paper,
    required this.card,
    required this.green,
    required this.deepGreen,
    required this.coral,
    required this.teal,
    required this.sky,
    required this.softGreen,
    required this.softSurface,
    required this.outline,
    required this.codeSurface,
    required this.codeText,
    required this.warning,
    required this.warningSurface,
    required this.error,
    required this.errorSurface,
  });

  static const light = AppColors(
    ink: Color(0xFF26332F),
    muted: Color(0xFF697771),
    paper: Color(0xFFF7F8F5),
    card: Colors.white,
    green: Color(0xFFE4C98A),
    deepGreen: Color(0xFF3D7062),
    coral: Color(0xFFC9776D),
    teal: Color(0xFF478F80),
    sky: Color(0xFF6899B6),
    softGreen: Color(0xFFE4EFEA),
    softSurface: Color(0xFFEEF2EF),
    outline: Color(0xFFDCE4DF),
    codeSurface: Color(0xFF243630),
    codeText: Color(0xFFE0EEE8),
    warning: Color(0xFF795B20),
    warningSurface: Color(0xFFF5EEDC),
    error: Color(0xFFA64F49),
    errorSurface: Color(0xFFF5E6E3),
  );

  static const dark = AppColors(
    ink: Color(0xFFEAF1ED),
    muted: Color(0xFFB1C0B9),
    paper: Color(0xFF18211F),
    card: Color(0xFF24312D),
    green: Color(0xFFE3C980),
    deepGreen: Color(0xFF8BC7B1),
    coral: Color(0xFFE19388),
    teal: Color(0xFF79C6B3),
    sky: Color(0xFF8AB8D0),
    softGreen: Color(0xFF30423B),
    softSurface: Color(0xFF2A3732),
    outline: Color(0xFF40514A),
    codeSurface: Color(0xFF111A18),
    codeText: Color(0xFFE0EEE8),
    warning: Color(0xFFE6C47A),
    warningSurface: Color(0xFF3D382A),
    error: Color(0xFFF0A49A),
    errorSurface: Color(0xFF442E2B),
  );

  final Color ink;
  final Color muted;
  final Color paper;
  final Color card;
  final Color green;
  final Color deepGreen;
  final Color coral;
  final Color teal;
  final Color sky;
  final Color softGreen;
  final Color softSurface;
  final Color outline;
  final Color codeSurface;
  final Color codeText;
  final Color warning;
  final Color warningSurface;
  final Color error;
  final Color errorSurface;

  Color accentSurface(Color accent, {required Brightness brightness}) {
    if (brightness == Brightness.light) return accent;
    return Color.alphaBlend(accent.withValues(alpha: .18), card);
  }

  @override
  AppColors copyWith({
    Color? ink,
    Color? muted,
    Color? paper,
    Color? card,
    Color? green,
    Color? deepGreen,
    Color? coral,
    Color? teal,
    Color? sky,
    Color? softGreen,
    Color? softSurface,
    Color? outline,
    Color? codeSurface,
    Color? codeText,
    Color? warning,
    Color? warningSurface,
    Color? error,
    Color? errorSurface,
  }) {
    return AppColors(
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      paper: paper ?? this.paper,
      card: card ?? this.card,
      green: green ?? this.green,
      deepGreen: deepGreen ?? this.deepGreen,
      coral: coral ?? this.coral,
      teal: teal ?? this.teal,
      sky: sky ?? this.sky,
      softGreen: softGreen ?? this.softGreen,
      softSurface: softSurface ?? this.softSurface,
      outline: outline ?? this.outline,
      codeSurface: codeSurface ?? this.codeSurface,
      codeText: codeText ?? this.codeText,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      card: Color.lerp(card, other.card, t)!,
      green: Color.lerp(green, other.green, t)!,
      deepGreen: Color.lerp(deepGreen, other.deepGreen, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
      softGreen: Color.lerp(softGreen, other.softGreen, t)!,
      softSurface: Color.lerp(softSurface, other.softSurface, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      codeText: Color.lerp(codeText, other.codeText, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSurface: Color.lerp(errorSurface, other.errorSurface, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
