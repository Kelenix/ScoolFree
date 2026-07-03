import 'package:flutter/widgets.dart';

/// Tokens d'espacement, de rayon et de dimensions tactiles.
///
/// Échelle basée sur 4 dp. Centralisée pour garantir la cohérence visuelle et
/// éviter les valeurs magiques dans les widgets.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Marge de contenu par défaut des écrans.
  static const EdgeInsets screenPadding = EdgeInsets.all(lg);
}

/// Rayons de bordure (coins arrondis « friendly »).
class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
}

/// Dimensions tactiles minimales (accessibilité : zones ≥ 48 dp).
class AppTouch {
  const AppTouch._();

  static const double minTarget = 48;
  static const double buttonHeight = 56;
}
