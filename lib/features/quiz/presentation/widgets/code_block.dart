import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_spacing.dart';

/// Bloc de code monospace au fond sombre, coins arrondis. Le code n'est jamais
/// traduit ; il s'affiche tel quel (retours à la ligne préservés).
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2B34),
        borderRadius: AppRadius.card,
        border: Border.all(color: const Color(0xFF2C3E48), width: 1.5),
      ),
      child: SelectableText(
        code,
        style: GoogleFonts.robotoMono(
          fontSize: 13.5,
          height: 1.5,
          color: const Color(0xFFE6EDF3),
        ),
      ),
    );
  }
}
