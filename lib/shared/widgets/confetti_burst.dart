import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Pluie de confettis « maison » (CustomPainter, aucune dépendance) jouée une
/// seule fois au montage. À poser dans un [Stack] au-dessus du contenu à fêter :
///
/// ```dart
/// Stack(children: [content, const Positioned.fill(child: ConfettiBurst())])
/// ```
///
/// Les particules jaillissent du centre haut puis retombent avec gravité et
/// rotation, et s'estompent en fin de course. Ignore les interactions tactiles.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({
    super.key,
    this.particleCount = 44,
    this.duration = const Duration(milliseconds: 2200),
    this.colors,
  });

  final int particleCount;
  final Duration duration;

  /// Couleurs des confettis ; par défaut la palette gamification ScoolFree.
  final List<Color>? colors;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  late final List<_Particle> _particles;

  static const List<Color> _defaultColors = [
    Color(0xFF58CC02), // vert marque
    Color(0xFF1CB0F6), // bleu
    Color(0xFFFFC800), // or XP
    Color(0xFFFF9600), // flamme
    Color(0xFFCE82FF), // légendaire
    Color(0xFFFF4B4B), // cœur
  ];

  @override
  void initState() {
    super.initState();
    final rng = math.Random();
    final colors = widget.colors ?? _defaultColors;
    _particles = List.generate(widget.particleCount, (i) {
      // Jaillissement en éventail depuis le haut-centre.
      final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * math.pi * 1.1;
      final speed = 0.55 + rng.nextDouble() * 0.75;
      return _Particle(
        color: colors[i % colors.length],
        origin: Offset(0.5 + (rng.nextDouble() - 0.5) * 0.3, 0.28),
        velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
        size: 5 + rng.nextDouble() * 5,
        spin: (rng.nextDouble() - 0.5) * 10,
        isCircle: rng.nextBool(),
        delay: rng.nextDouble() * 0.15,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(_particles, _controller.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.color,
    required this.origin,
    required this.velocity,
    required this.size,
    required this.spin,
    required this.isCircle,
    required this.delay,
  });

  final Color color;
  final Offset origin; // fraction de la taille du canvas
  final Offset velocity; // fraction / unité de temps
  final double size; // pixels logiques
  final double spin; // radians sur toute la durée
  final bool isCircle;
  final double delay; // fraction de la durée avant départ
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);

  final List<_Particle> particles;
  final double t; // 0..1

  static const double _gravity = 1.6;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      // Trajectoire balistique en coordonnées fractionnaires.
      final dx = p.origin.dx + p.velocity.dx * local;
      final dy =
          p.origin.dy + p.velocity.dy * local + _gravity * local * local / 2;
      if (dy > 1.15) continue;
      // Fondu sur le dernier tiers.
      final opacity = local < 0.66 ? 1.0 : (1 - (local - 0.66) / 0.34);
      paint.color = p.color.withValues(alpha: opacity.clamp(0.0, 1.0));

      final center = Offset(dx * size.width, dy * size.height);
      if (p.isCircle) {
        canvas.drawCircle(center, p.size / 2, paint);
      } else {
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(p.spin * local);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
            const Radius.circular(1.5),
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.t != t;
}
