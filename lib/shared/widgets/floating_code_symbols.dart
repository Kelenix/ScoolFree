import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Nuage de langages et symboles de code qui dérivent doucement, à poser en
/// arrière-plan d'un écran de marque (atterrissage, splash…). Léger : un seul
/// contrôleur pour tous les symboles, aucune interaction.
class FloatingCodeSymbols extends StatefulWidget {
  const FloatingCodeSymbols({super.key, this.opacity = 0.20});

  /// Opacité des symboles (blancs) sur le fond.
  final double opacity;

  @override
  State<FloatingCodeSymbols> createState() => _FloatingCodeSymbolsState();
}

class _FloatingCodeSymbolsState extends State<FloatingCodeSymbols>
    with SingleTickerProviderStateMixin {
  static const _symbols = [
    '</>', '<html>', 'CSS', 'JS', '{ }', 'SQL',
    'Python', '=>', 'Git', '#', 'if()', 'API',
    '&&', 'PHP', '★', 'Linux', ';', '<div>',
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          for (var i = 0; i < _symbols.length; i++) _buildSymbol(i),
        ],
      ),
    );
  }

  Widget _buildSymbol(int i) {
    // Position pseudo-aléatoire stable par index (alternance gauche/droite).
    final ax = math.sin(i * 2.3 + 0.7) * 0.95;
    final ay = -0.98 + (i / _symbols.length) * 1.9;
    final phase = i * 0.8;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value * 2 * math.pi + phase;
        return Align(
          alignment: Alignment(
            ax + math.sin(t) * 0.04,
            ay + math.cos(t * 0.7) * 0.03,
          ),
          child: Transform.rotate(
            angle: math.sin(t * 0.5) * 0.15,
            child: child,
          ),
        );
      },
      child: Text(
        _symbols[i],
        style: GoogleFonts.robotoMono(
          fontSize: 16 + (i % 4) * 6,
          fontWeight: FontWeight.w700,
          color: Colors.white.withValues(alpha: widget.opacity),
        ),
      ),
    );
  }
}
