import 'package:flutter/material.dart';

/// Compteur animé : la valeur « monte » de l'ancienne valeur vers la nouvelle
/// (effet machine à sous, façon Duolingo). Anime aussi au premier affichage
/// (0 → valeur) et à chaque mise à jour de [value].
class CountUp extends StatefulWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.builder,
    this.duration = const Duration(milliseconds: 900),
    this.animateOnMount = true,
  });

  final int value;

  /// Construit le rendu pour la valeur intermédiaire courante.
  final Widget Function(BuildContext context, int value) builder;
  final Duration duration;

  /// Si faux, la première valeur s'affiche sans animation (listes denses).
  final bool animateOnMount;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late int _from = widget.animateOnMount ? 0 : widget.value;
  late int _to = widget.value;

  @override
  void initState() {
    super.initState();
    if (_from != _to) _controller.forward();
  }

  @override
  void didUpdateWidget(CountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _from = oldWidget.value;
      _to = widget.value;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curve,
      builder: (context, _) {
        final v = (_from + (_to - _from) * curve.value).round();
        return widget.builder(context, v);
      },
    );
  }
}

/// Variante texte simple du compteur animé.
class CountUpText extends StatelessWidget {
  const CountUpText(
    this.value, {
    super.key,
    this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  final int value;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return CountUp(
      value: value,
      duration: duration,
      builder: (context, v) => Text('$v', style: style),
    );
  }
}
