import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_x.dart';

/// Tuile sélectionnable réutilisable (options d'orientation, objectif, niveau).
/// Bordure et fond changent à la sélection ; zone tactile ≥ 48 dp.
class SelectTile extends StatelessWidget {
  const SelectTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.description,
    this.icon,
  });

  final String label;
  final String? description;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.colors.primary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            constraints: const BoxConstraints(minHeight: AppTouch.minTarget),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: selected
                  ? accent.withValues(alpha: 0.10)
                  : context.theme.cardTheme.color,
              borderRadius: AppRadius.card,
              border: Border.all(
                color: selected ? accent : context.scool.border,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: selected ? accent : context.scool.textMuted),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: context.text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      if (description != null) ...[
                        const SizedBox(height: 2),
                        Text(description!,
                            style: context.text.bodySmall
                                ?.copyWith(color: context.scool.textMuted)),
                      ],
                    ],
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
