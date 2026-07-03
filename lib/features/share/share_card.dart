import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

/// Contenu d'une carte de partage brandée (INTAKE 5.1) : un accomplissement
/// (série, quiz terminé, succès débloqué, parcours) mis en scène.
class ShareCardData {
  const ShareCardData({
    required this.icon,
    required this.headline,
    required this.subline,
    this.accent = AppColors.primary,
  });

  final IconData icon;
  final String headline;
  final String subline;
  final Color accent;
}

/// Carte visuelle brandée (format ~carré, lisible en story/message).
/// Rendue hors-ligne puis capturée en image pour le partage.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.data});

  final ShareCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      height: 360,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [data.accent, Color.lerp(data.accent, Colors.black, 0.35)!],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Marque
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.school_rounded, color: data.accent, size: 22),
              ),
              const SizedBox(width: 10),
              Text(
                'ScoolFree',
                style: GoogleFonts.nunito(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Accomplissement
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, color: Colors.white, size: 44),
          ),
          const SizedBox(height: 18),
          Text(
            data.headline,
            style: GoogleFonts.nunito(
              fontSize: 30,
              height: 1.15,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.subline,
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
