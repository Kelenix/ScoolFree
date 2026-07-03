import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Illustration unDraw affichée telle quelle (fond transparent), intégrée au
/// fond de l'interface — pas de carte derrière.
class AppIllustration extends StatelessWidget {
  const AppIllustration(this.name, {super.key, this.height = 160});

  /// Nom du fichier sans extension (ex. 'onboarding_welcome').
  final String name;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SvgPicture.asset(
        'assets/illustrations/$name.svg',
        height: height,
        placeholderBuilder: (_) => SizedBox(height: height),
      ),
    );
  }
}
