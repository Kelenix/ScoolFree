import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../features/challenge/application/challenge_controller.dart';
import '../../../features/content/application/content_providers.dart';
import '../../../features/hearts/application/hearts_controller.dart';
import '../../../features/league/application/league_controller.dart';
import '../../../features/league/domain/league.dart';
import '../../../features/progress/application/progress_controller.dart';
import '../../../features/review/application/spaced_repetition_controller.dart';
import '../../../features/content/domain/professions_catalog.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/gradient_header.dart';
import '../../../shared/widgets/mascot.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_card.dart';
import '../../../shared/widgets/scool_progress_bar.dart';
import '../../../shared/widgets/stat_pill.dart';

/// Accueil dynamique : en-tête vivant (série, vies, XP réels), reprise du dernier
/// module, objectif du jour qui se remplit, révisions du jour.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final professionSlug = ref.watch(activeProfessionProvider);
    final professionName = professionDisplayName(professionSlug);
    final hearts = ref.watch(heartsControllerProvider);
    final progress = ref.watch(progressControllerProvider);
    final heartsLabel = hearts.unlimited ? '∞' : '${hearts.hearts}';

    // Titre de la carte : le module à reprendre s'il y en a un (non terminé),
    // sinon le nom du métier (« Continue ton parcours »).
    final resumeTitle = (progress.resumeModuleId != null &&
            (progress.lastModuleTitle?.isNotEmpty ?? false))
        ? progress.lastModuleTitle!
        : professionName;

    return Scaffold(
      // Pas de SafeArea en haut : l'en-tête dégradé s'étend sous la barre de
      // statut (edge-to-edge) et gère lui-même sa marge.
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(
            l10n: l10n,
            heartsLabel: heartsLabel,
            streak: progress.streak,
            xp: progress.totalXp,
            activeToday: progress.secondsToday > 0,
            // L'en-tête prend la couleur d'accent du métier en cours.
            accent: professionColor(professionSlug),
          ),
          Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Les cartes apparaissent en cascade (60 ms de décalage chacune).
                _Staggered(
                  index: 0,
                  child: _ContinueCard(
                    l10n: l10n,
                    title: resumeTitle,
                    onTap: () {
                      // Reprend le module en cours seulement s'il n'est pas terminé ;
                      // sinon bascule sur l'onglet Parcours (module suivant en évidence).
                      final resumeId = progress.resumeModuleId;
                      if (resumeId != null) {
                        context.pushNamed(
                          'module',
                          pathParameters: {'id': resumeId},
                        );
                      } else {
                        context.goNamed('parcours');
                      }
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Staggered(
                  index: 1,
                  child: _DailyGoalCard(
                    l10n: l10n,
                    minutesToday: progress.minutesToday,
                    goalMinutes: progress.goalMinutes,
                    progress: progress.dailyProgress,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Staggered(
                  index: 2,
                  child: _LeagueCard(
                    l10n: l10n,
                    league: kLeagues[ref.watch(leagueControllerProvider)],
                    onTap: () => context.pushNamed('league'),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Staggered(
                  index: 3,
                  child: _ChallengeCard(
                    l10n: l10n,
                    done: ref.watch(challengeDoneThisWeekProvider),
                    onTap: () => context.pushNamed('challenge'),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Staggered(
                  index: 4,
                  child: _ReviewCard(
                    l10n: l10n,
                    dueCount: ref.watch(dueReviewCountProvider),
                    onTap: () => context.pushNamed('review'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.l10n,
    required this.heartsLabel,
    required this.streak,
    required this.xp,
    required this.activeToday,
    required this.accent,
  });

  final AppLocalizations l10n;
  final String heartsLabel;
  final int streak;
  final int xp;

  /// Vrai si l'utilisateur a déjà appris aujourd'hui (série sécurisée).
  final bool activeToday;

  /// Couleur d'accent du métier actif.
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return GradientHeader(
      color: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeGreeting,
                  style: context.text.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              // Mascotte robot ScoolFree.
              const Mascot(MascotPose.base, height: 64),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              StatPill(
                icon: Icons.local_fire_department,
                value: '$streak',
                color: context.scool.streakFlame,
                onSurface: true,
                countUp: true,
                // Flamme vivante quand la série est sécurisée aujourd'hui,
                // grisée tant qu'aucune activité du jour (série en danger).
                pulse: streak > 0 && activeToday,
                dimmed: streak > 0 && !activeToday,
              ),
              const SizedBox(width: AppSpacing.sm),
              StatPill(
                icon: Icons.favorite,
                value: heartsLabel,
                color: context.scool.heart,
                onSurface: true,
              ),
              const SizedBox(width: AppSpacing.sm),
              StatPill(
                icon: Icons.bolt,
                value: '$xp',
                color: context.scool.xpGold,
                onSurface: true,
                countUp: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Apparition en cascade : glissement montant + fondu, décalé de 60 ms par
/// carte pour donner du rythme à l'arrivée sur l'accueil.
class _Staggered extends StatefulWidget {
  const _Staggered({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_Staggered> createState() => _StaggeredState();
}

class _StaggeredState extends State<_Staggered>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 * widget.index), () {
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
    final curved =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero)
            .animate(curved),
        child: widget.child,
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.l10n,
    required this.title,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScoolCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.15),
                    borderRadius: AppRadius.card,
                  ),
                  child: Icon(Icons.code, color: context.colors.primary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeContinueTitle,
                        style: context.text.bodySmall?.copyWith(
                          color: context.scool.textMuted,
                        ),
                      ),
                      Text(
                        title,
                        style: context.text.titleLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.homeOpenTrack,
              icon: Icons.play_arrow_rounded,
              onPressed: onTap,
            ),
          ],
        ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({
    required this.l10n,
    required this.minutesToday,
    required this.goalMinutes,
    required this.progress,
  });

  final AppLocalizations l10n;
  final int minutesToday;
  final int goalMinutes;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return ScoolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_rounded, color: context.scool.xpGold),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.homeDailyGoalTitle, style: context.text.titleLarge),
              const Spacer(),
              Text(
                l10n.homeGoalProgress(minutesToday, goalMinutes),
                style: context.text.titleMedium?.copyWith(
                  color: context.scool.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ScoolProgressBar(value: progress, color: context.scool.xpGold),
        ],
      ),
    );
  }
}

class _LeagueCard extends StatelessWidget {
  const _LeagueCard({
    required this.l10n,
    required this.league,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final League league;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScoolCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: league.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(league.icon, color: league.color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.leagueTitle, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  l10n.homeLeagueSubtitle(league.name),
                  style: context.text.bodySmall?.copyWith(
                    color: league.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.scool.textMuted),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.l10n,
    required this.done,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.scool.legendary;
    return ScoolCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.bolt_rounded, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.challengeTitle, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  l10n.challengeSubtitle(20),
                  style: context.text.bodySmall?.copyWith(
                    color: context.scool.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: done ? 0.0 : 0.15),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              done ? l10n.homeChallengeDone : l10n.homeChallengeCta,
              style: context.text.labelLarge?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.l10n,
    required this.dueCount,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final int dueCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasDue = dueCount > 0;
    return ScoolCard(
      onTap: hasDue ? onTap : null,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.scool.legendary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.refresh_rounded, color: context.scool.legendary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.homeReviewTitle, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  hasDue ? l10n.homeReviewDue(dueCount) : l10n.homeReviewEmpty,
                  style: context.text.bodySmall?.copyWith(
                    color: hasDue
                        ? context.scool.legendary
                        : context.scool.textMuted,
                    fontWeight: hasDue ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
          if (hasDue) Icon(Icons.chevron_right, color: context.scool.textMuted),
        ],
      ),
    );
  }
}
