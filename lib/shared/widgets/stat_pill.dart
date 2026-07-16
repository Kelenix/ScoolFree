import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_x.dart';
import 'count_up.dart';

/// Pastille statistique (icône vectorielle + valeur) : cœurs, streak, XP…
/// Compacte, colorée, réutilisée dans l'en-tête d'accueil.
class StatPill extends StatelessWidget {
  const StatPill({
    super.key,
    required this.icon,
    required this.value,
    required this.color,
    this.onSurface = false,
    this.countUp = false,
    this.pulse = false,
    this.dimmed = false,
  });

  final IconData icon;
  final String value;
  final Color color;

  /// Vrai si posée sur une surface colorée (en-tête) → texte blanc.
  final bool onSurface;

  /// Anime la valeur (compteur qui monte) si elle est numérique.
  final bool countUp;

  /// Fait pulser doucement l'icône (ex. flamme d'une série active).
  final bool pulse;

  /// Atténue la pastille (ex. série en danger : pas encore d'activité du jour).
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = onSurface ? Colors.white : color;
    final Color textColor =
        onSurface ? Colors.white : context.text.titleMedium!.color!;
    final TextStyle? style = context.text.titleMedium
        ?.copyWith(fontWeight: FontWeight.w800, color: textColor);
    final int? number = countUp ? int.tryParse(value) : null;

    Widget iconWidget = Icon(icon, size: 20, color: iconColor);
    if (pulse) iconWidget = _PulsingIcon(child: iconWidget);

    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Container(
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
            iconWidget,
            const SizedBox(width: AppSpacing.xs),
            if (number != null)
              CountUpText(number, style: style)
            else
              Text(value, style: style),
          ],
        ),
      ),
    );
  }
}

/// Pulsation douce en boucle (échelle 1.0 ↔ 1.18).
class _PulsingIcon extends StatefulWidget {
  const _PulsingIcon({required this.child});
  final Widget child;

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 1.18).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: widget.child,
    );
  }
}
