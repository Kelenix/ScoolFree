import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_x.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confetti_burst.dart';
import '../../../../shared/widgets/count_up.dart';
import '../../../../shared/widgets/mascot.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../badges/domain/badge.dart';
import '../../../share/share_card.dart';
import '../../../share/share_sheet.dart';

/// Écran de fin de quiz : score, XP et félicitations, avec une petite animation.
class QuizResultView extends StatelessWidget {
  const QuizResultView({
    super.key,
    required this.correct,
    required this.total,
    required this.xp,
    required this.onFinish,
    this.newBadges = const [],
  });

  final int correct;
  final int total;
  final int xp;
  final VoidCallback onFinish;
  final List<ScoolBadge> newBadges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool goodScore = total > 0 && correct / total >= 0.6;
    return SafeArea(
      child: Stack(
        children: [
          // Confettis plein écran derrière le contenu quand le score est bon.
          if (goodScore) const Positioned.fill(child: ConfettiBurst()),
          Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          children: [
            const Spacer(),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (context, t, child) =>
                  Transform.scale(scale: t.clamp(0, 1.2), child: child),
              // Mascotte : trophée si bon score, encouragement sinon.
              child: Mascot(
                goodScore ? MascotPose.trophy : MascotPose.encourage,
                height: 150,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(l10n.quizResultTitle, style: context.text.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.quizGreatJob,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge
                    ?.copyWith(color: context.scool.textMuted)),
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PopIn(
                  delayMs: 250,
                  child: _ResultBadge(
                    icon: Icons.check_circle_rounded,
                    color: context.scool.success,
                    label: l10n.quizScoreLabel(correct, total),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                _PopIn(
                  delayMs: 500,
                  // XP qui « comptent » vers le haut, effet récompense.
                  child: CountUp(
                    value: xp,
                    duration: const Duration(milliseconds: 1200),
                    builder: (context, v) => _ResultBadge(
                      icon: Icons.bolt,
                      color: context.scool.xpGold,
                      label: l10n.quizXpEarned(v),
                    ),
                  ),
                ),
              ],
            ),
            if (newBadges.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.badgeUnlocked,
                  style: context.text.titleMedium
                      ?.copyWith(color: context.scool.legendary)),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.lg,
                children: [
                  for (final (i, b) in newBadges.indexed)
                    _PopIn(
                      delayMs: 700 + i * 180,
                      child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: context.scool.legendary
                                .withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(b.icon,
                              color: context.scool.legendary, size: 32),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: 80,
                          child: Text(b.name,
                              textAlign: TextAlign.center,
                              style: context.text.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                      ],
                      ),
                    ),
                ],
              ),
            ],
            const Spacer(),
            // Partage social (INTAKE 5.1) : carte brandée du score.
            TextButton.icon(
              onPressed: () => showShareSheet(
                context,
                ShareCardData(
                  icon: Icons.emoji_events_rounded,
                  headline: l10n.shareQuizHeadline(correct, total),
                  subline: l10n.shareSubline,
                  accent: context.scool.xpGold,
                ),
                message: l10n.shareMessage,
              ),
              icon: const Icon(Icons.share_rounded),
              label: Text(l10n.quizShare),
            ),
            const SizedBox(height: AppSpacing.sm),
            PrimaryButton(label: l10n.quizFinish, onPressed: onFinish),
          ],
        ),
          ),
        ],
      ),
    );
  }
}

/// Apparition différée avec rebond (cascade des éléments de résultat).
class _PopIn extends StatefulWidget {
  const _PopIn({required this.child, this.delayMs = 0});
  final Widget child;
  final int delayMs;

  @override
  State<_PopIn> createState() => _PopInState();
}

class _PopInState extends State<_PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: ScaleTransition(scale: scale, child: widget.child),
    );
  }
}

class _ResultBadge extends StatelessWidget {
  const _ResultBadge(
      {required this.icon, required this.color, required this.label});
  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.card,
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Text(label,
              style: context.text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
