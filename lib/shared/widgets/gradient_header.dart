import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// En-tête à dégradé aux coins inférieurs arrondis, pour un rendu vivant façon
/// application ludique. S'étend **sous la barre de statut** (edge-to-edge) :
/// le dégradé remplit le haut de l'écran et les icônes système passent en blanc.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
    this.color,
  });

  final Widget child;
  final EdgeInsets padding;

  /// Couleur de base du dégradé (accent du métier actif) ; vert de marque par
  /// défaut. La teinte foncée est dérivée automatiquement.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final double statusBar = MediaQuery.of(context).padding.top;
    final Color base = color ?? AppColors.primary;
    final HSLColor hsl = HSLColor.fromColor(base);
    final Color darkEnd =
        hsl.withLightness((hsl.lightness - 0.10).clamp(0.0, 1.0)).toColor();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Icônes de statut blanches sur le dégradé, SANS toucher à la barre de
      // navigation du bas (SystemUiOverlayStyle.light la forcerait en noir).
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Container(
        width: double.infinity,
        padding: padding.copyWith(top: padding.top + statusBar),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [base, darkEnd],
          ),
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(28)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
