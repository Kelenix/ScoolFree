import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../application/league_controller.dart';
import '../domain/league.dart';

/// Écran de ligue : palier courant + classement hebdomadaire (concurrents
/// simulés en dev). Zones de promotion (haut) et relégation (bas) mises en avant.
class LeagueScreen extends ConsumerWidget {
  const LeagueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tierIndex = ref.watch(leagueControllerProvider);
    final league = kLeagues[tierIndex];
    final standings = ref.watch(leagueStandingsProvider);
    final userRank = standings.indexWhere((c) => c.isUser);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.leagueTitle)),
      body: SafeArea(
        child: Column(
          children: [
            _Banner(league: league),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Row(
                children: [
                  Text(l10n.leagueWeeklyRanking,
                      style: context.text.titleMedium),
                  const Spacer(),
                  Text(l10n.leagueYourRank(userRank + 1, standings.length),
                      style: context.text.bodySmall
                          ?.copyWith(color: context.scool.textMuted)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxxl),
                itemCount: standings.length,
                itemBuilder: (context, i) {
                  final zoneLabel = i == kPromoteZone
                      ? l10n.leaguePromotion
                      : i == standings.length - kDemoteZone
                          ? l10n.leagueRelegation
                          : null;
                  return Column(
                    children: [
                      if (zoneLabel != null) _ZoneDivider(label: zoneLabel),
                      _Row(
                        rank: i + 1,
                        competitor: standings[i],
                        league: league,
                        promoting: i < kPromoteZone,
                        relegating: i >= standings.length - kDemoteZone,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.league});
  final League league;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: AppSpacing.screenPadding,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: league.color,
        borderRadius: AppRadius.card,
        boxShadow: [
          BoxShadow(
              color: league.color.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Icon(league.icon, color: Colors.white, size: 34),
          const SizedBox(width: AppSpacing.md),
          Text('Ligue ${league.name}',
              style: context.text.headlineMedium?.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}

class _ZoneDivider extends StatelessWidget {
  const _ZoneDivider({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final promote = label != AppLocalizations.of(context).leagueRelegation;
    final color = promote ? context.scool.success : context.scool.danger;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Divider(color: color.withValues(alpha: 0.5))),
          const SizedBox(width: AppSpacing.sm),
          Text(label.toUpperCase(),
              style: context.text.labelLarge?.copyWith(color: color)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Divider(color: color.withValues(alpha: 0.5))),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.rank,
    required this.competitor,
    required this.league,
    required this.promoting,
    required this.relegating,
  });

  final int rank;
  final Competitor competitor;
  final League league;
  final bool promoting;
  final bool relegating;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Color rankColor = promoting
        ? context.scool.success
        : relegating
            ? context.scool.danger
            : context.scool.textMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: competitor.isUser
            ? league.color.withValues(alpha: 0.12)
            : context.theme.cardTheme.color,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: competitor.isUser ? league.color : context.scool.border,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text('$rank',
                textAlign: TextAlign.center,
                style: context.text.titleMedium
                    ?.copyWith(color: rankColor, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(competitor.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium?.copyWith(
                    fontWeight:
                        competitor.isUser ? FontWeight.w800 : FontWeight.w600)),
          ),
          Text(l10n.leagueXp(competitor.xp),
              style: context.text.bodyMedium
                  ?.copyWith(color: context.scool.textMuted)),
        ],
      ),
    );
  }
}
