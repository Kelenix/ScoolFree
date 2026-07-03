import 'package:flutter/material.dart';

import '../../core/theme/theme_x.dart';

/// Barre de progression animée et arrondie (objectif du jour, avancement d'un
/// module, progression d'un quiz). Valeur entre 0.0 et 1.0.
class ScoolProgressBar extends StatelessWidget {
  const ScoolProgressBar({
    super.key,
    required this.value,
    this.height = 16,
    this.color,
  });

  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final double clamped = value.clamp(0.0, 1.0);
    final Color fill = color ?? context.colors.primary;

    return Semantics(
      value: '${(clamped * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Stack(
          children: [
            Container(height: height, color: context.scool.border),
            LayoutBuilder(
              builder: (context, constraints) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  height: height,
                  width: constraints.maxWidth * clamped,
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(height),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
