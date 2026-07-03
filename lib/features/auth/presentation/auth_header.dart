import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// En-tête de marque (logo + nom) partagé par les écrans de connexion et
/// d'inscription : comble l'espace vide en haut et renforce l'identité.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          'assets/logo.png',
          height: 92,
          filterQuality: FilterQuality.high,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'ScoolFree',
          style: GoogleFonts.nunito(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
