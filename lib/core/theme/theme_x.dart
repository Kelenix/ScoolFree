import 'package:flutter/material.dart';

import 'scool_colors.dart';

/// Extensions de confort pour accéder au thème dans les widgets sans répétition.
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;

  /// Couleurs sémantiques ScoolFree (gamification, feedback).
  ScoolColors get scool => Theme.of(this).extension<ScoolColors>()!;
}
