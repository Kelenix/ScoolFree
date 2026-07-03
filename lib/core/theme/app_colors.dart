import 'package:flutter/material.dart';

/// Palette brute (design tokens) de ScoolFree.
///
/// Identité vive et ludique (énergie « Duolingo-like ») mais propre à ScoolFree.
/// Ces constantes ne sont PAS utilisées directement dans les widgets : elles
/// alimentent [ThemeData] et l'extension de thème [ScoolColors]. Les widgets
/// lisent toujours les couleurs via le thème (jamais de valeur en dur).
class AppColors {
  const AppColors._();

  // Couleur de marque — vert vif (validation, progression, action principale).
  static const Color primary = Color(0xFF58CC02);
  static const Color primaryDark = Color(0xFF58A700); // état pressé / ombre 3D
  static const Color primaryContainer = Color(0xFFD7FFB8);

  // Secondaire — bleu (liens, éléments d'information, secondaire).
  static const Color secondary = Color(0xFF1CB0F6);
  static const Color secondaryDark = Color(0xFF1899D6);

  // Accents sémantiques de gamification.
  static const Color xpGold = Color(0xFFFFC800); // XP / récompenses
  static const Color streakFlame = Color(0xFFFF9600); // flamme du streak
  static const Color heart = Color(0xFFFF4B4B); // cœurs / vies
  static const Color legendary = Color(0xFFCE82FF); // rangs élevés, premium

  // États de feedback quiz.
  static const Color success = Color(0xFF58CC02);
  static const Color successContainer = Color(0xFFD7FFB8);
  static const Color error = Color(0xFFFF4B4B);
  static const Color errorContainer = Color(0xFFFFDFE0);

  // Neutres — mode clair.
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF7F7F7);
  static const Color lightBorder = Color(0xFFE5E5E5);
  static const Color lightTextStrong = Color(0xFF3C3C3C);
  static const Color lightTextMuted = Color(0xFFAFAFAF);

  // Neutres — mode sombre.
  static const Color darkBackground = Color(0xFF131F24);
  static const Color darkSurface = Color(0xFF202F36);
  static const Color darkBorder = Color(0xFF37464F);
  static const Color darkTextStrong = Color(0xFFF1F7FB);
  static const Color darkTextMuted = Color(0xFF8FA3AD);
}
