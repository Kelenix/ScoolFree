import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_x.dart';

/// Effet « shimmer » maison (aucune dépendance) : un reflet clair balaye en
/// boucle les blocs de squelette pendant le chargement — l'app paraît plus
/// rapide qu'avec un spinner centré.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          final dx = (_controller.value * 2 - 1) * bounds.width * 1.5;
          return LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.transparent,
              Colors.white.withValues(alpha: 0.35),
              Colors.transparent,
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _SlideGradientTransform(dx),
          ).createShader(bounds);
        },
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _SlideGradientTransform extends GradientTransform {
  const _SlideGradientTransform(this.dx);
  final double dx;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(dx, 0, 0);
}

/// Bloc de squelette : rectangle arrondi couleur bordure (clair/sombre OK).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = AppRadius.md,
    this.shape = BoxShape.rectangle,
  });

  final double width;
  final double height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.scool.border,
        shape: shape,
        borderRadius:
            shape == BoxShape.circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Squelette générique « liste de cartes » : remplaçant direct du spinner pour
/// les écrans de contenu (catalogue, leçon, glossaire…).
class SkeletonCards extends StatelessWidget {
  const SkeletonCards({super.key, this.count = 4, this.cardHeight = 96});

  final int count;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView.separated(
        padding: AppSpacing.screenPadding,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
        itemBuilder: (_, _) => SkeletonBox(
          height: cardHeight,
          radius: AppRadius.lg,
        ),
      ),
    );
  }
}

/// Squelette du parcours : bannière de niveau puis chemin de nœuds en zigzag.
class SkeletonPath extends StatelessWidget {
  const SkeletonPath({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        padding: AppSpacing.screenPadding,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          const SkeletonBox(height: 68, radius: AppRadius.lg),
          const SizedBox(height: AppSpacing.xl),
          for (final align in const [0.0, 0.55, 0.0, -0.55, 0.0])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Align(
                alignment: Alignment(align, 0),
                child: const SkeletonBox(
                    width: 68, height: 68, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}
