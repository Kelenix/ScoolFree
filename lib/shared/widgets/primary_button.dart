import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_x.dart';

/// Bouton principal ludique avec effet « 3D » (ombre pleine sous le bouton qui
/// s'enfonce à l'appui), gros et tactile (hauteur ≥ 56 dp, zone ≥ 48 dp).
///
/// Gère un état de chargement (`isLoading`) et désactivé (`onPressed == null`).
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.color,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Couleur de fond ; par défaut la couleur primaire du thème.
  final Color? color;
  final IconData? icon;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final Color base = widget.color ?? context.colors.primary;
    final Color shadow = context.scool.buttonShadow;
    const double depth = 4;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTap: _enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 60),
          height: AppTouch.buttonHeight,
          transform: Matrix4.translationValues(0, _pressed ? depth : 0, 0),
          decoration: BoxDecoration(
            color: _enabled ? base : context.scool.border,
            borderRadius: AppRadius.button,
            boxShadow: _pressed || !_enabled
                ? null
                : [
                    BoxShadow(
                      color: shadow,
                      offset: const Offset(0, depth),
                      blurRadius: 0,
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: widget.isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: Colors.white, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Text(
                      widget.label,
                      style: context.text.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
