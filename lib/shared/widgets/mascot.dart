import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Poses disponibles de la mascotte robot ScoolFree (SVG dans assets/mascot/).
enum MascotPose { base, celebrate, encourage, sad, sleep, think, trophy }

/// Mascotte robot de l'app — l'équivalent de « Duo » pour ScoolFree.
/// SVG à fond transparent, avec un léger **flottement animé** (désactivable).
class Mascot extends StatefulWidget {
  const Mascot(this.pose, {super.key, this.height = 120, this.animate = true});

  final MascotPose pose;
  final double height;

  /// Flottement vertical doux en boucle (désactiver pour les listes denses).
  final bool animate;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Fichier par pose. `sad.svg` contient deux robots (défaut de génération) →
  /// on utilise la variante `sad1.svg` (un seul robot).
  static String _fileFor(MascotPose pose) => switch (pose) {
        MascotPose.sad => 'sad1',
        _ => pose.name,
      };

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture.asset(
      'assets/mascot/${_fileFor(widget.pose)}.svg',
      height: widget.height,
      // En cas d'asset manquant, on ne casse pas l'écran.
      placeholderBuilder: (_) => SizedBox(height: widget.height),
    );

    if (!widget.animate) return svg;

    // Flottement sinusoïdal (±4 % de la hauteur), discret et vivant.
    final double amplitude = widget.height * 0.04;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.translate(
        offset: Offset(
            0, math.sin(_controller.value * 2 * math.pi) * amplitude),
        child: child,
      ),
      child: svg,
    );
  }
}
