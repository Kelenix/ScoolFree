import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_x.dart';

/// Pastille statistique (icône vectorielle + valeur) : cœurs, streak, XP…
/// Compacte, colorée, réutilisée dans l'en-tête d'accueil.
class StatPill extends StatelessWidget {
  const StatPill({
    super.key,
    required this.icon,
    required this.value,
    required this.color,
    this.onSurface = false,
  });

  final IconData icon;
  final String value;
  final Color color;

  /// Vrai si posée sur une surface colorée (en-tête) → texte blanc.
  final bool onSurface;

  @override
  Widget build(BuildContext context) {
    final Color textColor = onSurface ? Colors.white : context.text.titleMedium!.color!;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: onSurface
            ? Colors.white.withValues(alpha: 0.18)
            : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: onSurface ? Colors.white : color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            value,
            style: context.text.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800, color: textColor),
          ),
        ],
      ),
    );
  }
}
