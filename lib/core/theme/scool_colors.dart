import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Extension de thème exposant les couleurs **sémantiques** de ScoolFree
/// (gamification, feedback quiz) au-delà de la `ColorScheme` Material standard.
///
/// Les widgets accèdent à ces couleurs via `Theme.of(context).extension<ScoolColors>()!`
/// plutôt qu'en important [AppColors] directement — cela garantit un basculement
/// clair/sombre correct et un point de vérité unique.
@immutable
class ScoolColors extends ThemeExtension<ScoolColors> {
  const ScoolColors({
    required this.heart,
    required this.streakFlame,
    required this.xpGold,
    required this.legendary,
    required this.success,
    required this.successContainer,
    required this.danger,
    required this.dangerContainer,
    required this.buttonShadow,
    required this.border,
    required this.textMuted,
  });

  final Color heart;
  final Color streakFlame;
  final Color xpGold;
  final Color legendary;
  final Color success;
  final Color successContainer;
  final Color danger;
  final Color dangerContainer;

  /// Ombre portée « 3D » sous les boutons (effet tactile ludique).
  final Color buttonShadow;
  final Color border;
  final Color textMuted;

  static const ScoolColors light = ScoolColors(
    heart: AppColors.heart,
    streakFlame: AppColors.streakFlame,
    xpGold: AppColors.xpGold,
    legendary: AppColors.legendary,
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    danger: AppColors.error,
    dangerContainer: AppColors.errorContainer,
    buttonShadow: AppColors.primaryDark,
    border: AppColors.lightBorder,
    textMuted: AppColors.lightTextMuted,
  );

  static const ScoolColors dark = ScoolColors(
    heart: AppColors.heart,
    streakFlame: AppColors.streakFlame,
    xpGold: AppColors.xpGold,
    legendary: AppColors.legendary,
    success: AppColors.success,
    successContainer: Color(0xFF25451A),
    danger: AppColors.error,
    dangerContainer: Color(0xFF4A2224),
    buttonShadow: Color(0xFF3A6B00),
    border: AppColors.darkBorder,
    textMuted: AppColors.darkTextMuted,
  );

  @override
  ScoolColors copyWith({
    Color? heart,
    Color? streakFlame,
    Color? xpGold,
    Color? legendary,
    Color? success,
    Color? successContainer,
    Color? danger,
    Color? dangerContainer,
    Color? buttonShadow,
    Color? border,
    Color? textMuted,
  }) {
    return ScoolColors(
      heart: heart ?? this.heart,
      streakFlame: streakFlame ?? this.streakFlame,
      xpGold: xpGold ?? this.xpGold,
      legendary: legendary ?? this.legendary,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      buttonShadow: buttonShadow ?? this.buttonShadow,
      border: border ?? this.border,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  ScoolColors lerp(ThemeExtension<ScoolColors>? other, double t) {
    if (other is! ScoolColors) return this;
    return ScoolColors(
      heart: Color.lerp(heart, other.heart, t)!,
      streakFlame: Color.lerp(streakFlame, other.streakFlame, t)!,
      xpGold: Color.lerp(xpGold, other.xpGold, t)!,
      legendary: Color.lerp(legendary, other.legendary, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      buttonShadow: Color.lerp(buttonShadow, other.buttonShadow, t)!,
      border: Color.lerp(border, other.border, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}
