import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_x.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/mascot.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../domain/quiz_models.dart';

/// Panneau de correction qui glisse depuis le bas : vert si correct, rouge sinon,
/// avec l'explication et le bouton « Continuer ».
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    super.key,
    required this.result,
    required this.onContinue,
    this.isPremium = true,
    this.encourage = false,
    this.onUpgrade,
  });

  final AnswerResult result;
  final VoidCallback onContinue;

  /// Affiche la mascotte d'encouragement (série d'erreurs en cours).
  final bool encourage;

  /// Gratuit : l'explication détaillée est réservée au Premium (INTAKE 1.6).
  final bool isPremium;
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scool = context.scool;
    final bool ok = result.correct;
    final Color accent = ok ? scool.success : scool.danger;
    final Color bg = ok ? scool.successContainer : scool.dangerContainer;

    final String? detail = ok
        ? result.explanation
        : (result.wrongExplanation ?? result.explanation);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, (1 - t) * 40),
        child: Opacity(opacity: t, child: child),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg,
            AppSpacing.lg, AppSpacing.lg + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(
          color: bg,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: accent, size: 30),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    ok ? l10n.quizCorrect : l10n.quizIncorrect,
                    style: context.text.titleLarge?.copyWith(color: accent),
                  ),
                ),
                if (!ok && encourage)
                  const Mascot(MascotPose.encourage, height: 56),
              ],
            ),
            if (detail != null && detail.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              if (isPremium)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: SingleChildScrollView(
                    child: Text(detail, style: context.text.bodyMedium),
                  ),
                )
              else
                // Gratuit : teaser vers l'abonnement (explication détaillée Premium).
                InkWell(
                  onTap: onUpgrade,
                  borderRadius: AppRadius.card,
                  child: Row(
                    children: [
                      Icon(Icons.lock_rounded, size: 18, color: accent),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(l10n.premiumExplanationTeaser,
                            style: context.text.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700, color: accent)),
                      ),
                      Icon(Icons.chevron_right, color: accent),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.commonContinue,
              color: accent,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
