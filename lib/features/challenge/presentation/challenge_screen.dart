import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_card.dart';
import '../../../shared/widgets/skeleton.dart';
import '../application/challenge_controller.dart';
import '../domain/weekly_challenge.dart';

/// Écran du défi de la semaine : présentation + lancement (ou état « relevé »).
class ChallengeScreen extends ConsumerWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final done = ref.watch(challengeDoneThisWeekProvider);
    final weekKey = ref.watch(currentWeekKeyProvider);
    final questionsAsync = ref.watch(challengeQuestionsProvider);
    final color = context.scool.legendary;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.challengeTitle)),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: done
                    ? Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.emoji_events_rounded,
                            size: 60, color: color),
                      )
                    // Fusée animée (LottieFiles) tant que le défi est à relever.
                    // JSON (et non .lottie/dotLottie qui n'est pas lisible par
                    // Lottie.asset et s'affichait en carré gris).
                    : Lottie.asset(
                        'assets/lottie/rocket_lunch.json',
                        height: 160,
                        errorBuilder: (context, error, stack) => Icon(
                            Icons.bolt_rounded,
                            size: 60,
                            color: color),
                      ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.challengeTitle,
                  textAlign: TextAlign.center,
                  style: context.text.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.challengeSubtitle(kChallengeQuestionCount),
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge
                      ?.copyWith(color: context.scool.textMuted)),
              const SizedBox(height: AppSpacing.xxl),
              if (done)
                ScoolCard(
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: color),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.challengeDoneTitle,
                                style: context.text.titleMedium),
                            const SizedBox(height: 2),
                            Text(l10n.challengeDoneBody,
                                style: context.text.bodySmall?.copyWith(
                                    color: context.scool.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              if (!done)
                questionsAsync.when(
                  // Squelette à la taille du bouton de lancement.
                  loading: () => const Shimmer(
                      child: SkeletonBox(height: 56, radius: AppRadius.md)),
                  error: (e, _) => PrimaryButton(
                    label: l10n.commonRetry,
                    onPressed: () => ref.invalidate(challengeQuestionsProvider),
                  ),
                  data: (questions) => PrimaryButton(
                    label: l10n.challengeStart,
                    icon: Icons.play_arrow_rounded,
                    color: color,
                    onPressed: questions.isEmpty
                        ? null
                        : () => context.pushReplacementNamed(
                              'challengeQuiz',
                              extra: (questions, weekKey),
                            ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
