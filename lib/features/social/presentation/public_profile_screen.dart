import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/scool_card.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/stat_pill.dart';
import '../../badges/domain/badge.dart';
import '../../progress/domain/rank.dart';
import '../application/public_profile_controller.dart';
import '../domain/public_profile.dart';

String _fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Affiche le profil public d'un utilisateur (par code partageable). Ne montre
/// que les sections que le propriétaire a rendues visibles (gating serveur).
class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(publicProfileProvider(code));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.publicProfileTitle)),
      body: SafeArea(
        child: async.when(
          loading: () => const SkeletonCards(count: 3, cardHeight: 120),
          error: (_, _) => _NotAvailable(l10n: l10n),
          data: (profile) => profile == null
              ? _NotAvailable(l10n: l10n)
              : _ProfileBody(l10n: l10n, profile: profile),
        ),
      ),
    );
  }
}

class _NotAvailable extends StatelessWidget {
  const _NotAvailable({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline_rounded,
                size: 48, color: context.scool.textMuted),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.publicProfileNotAvailable,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge
                    ?.copyWith(color: context.scool.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.l10n, required this.profile});
  final AppLocalizations l10n;
  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final derived = profile.asProgressState();
    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        _Header(l10n: l10n, profile: profile),
        if (profile.showParcours) ...[
          const SizedBox(height: AppSpacing.lg),
          _ParcoursCard(l10n: l10n, profile: profile),
        ],
        if (profile.showRank) ...[
          const SizedBox(height: AppSpacing.lg),
          _RankCard(l10n: l10n, rank: rankForXp(profile.totalXp ?? 0)),
        ],
        if (profile.showBadges) ...[
          const SizedBox(height: AppSpacing.lg),
          _BadgesCard(l10n: l10n, unlocked: evaluateBadges(derived)),
        ],
        if (profile.showStats) ...[
          const SizedBox(height: AppSpacing.lg),
          _StatsCard(l10n: l10n, profile: profile),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.l10n, required this.profile});
  final AppLocalizations l10n;
  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    return ScoolCard(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_rounded,
                size: 34, color: context.colors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.displayName, style: context.text.titleLarge),
                if (profile.memberSince != null) ...[
                  const SizedBox(height: 2),
                  Text(l10n.profileMemberSince(_fmtDate(profile.memberSince!)),
                      style: context.text.bodySmall
                          ?.copyWith(color: context.scool.textMuted)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParcoursCard extends StatelessWidget {
  const _ParcoursCard({required this.l10n, required this.profile});
  final AppLocalizations l10n;
  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    return ScoolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.publicProfileParcoursTitle, style: context.text.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (profile.professionName != null)
            Row(
              children: [
                Icon(Icons.school_rounded, color: context.colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                    child: Text(profile.professionName!,
                        style: context.text.titleMedium)),
              ],
            ),
          if (profile.professionName != null)
            const SizedBox(height: AppSpacing.sm),
          Text(l10n.publicProfileModulesCompleted(profile.completedCount ?? 0),
              style: context.text.bodyMedium
                  ?.copyWith(color: context.scool.textMuted)),
        ],
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.l10n, required this.rank});
  final AppLocalizations l10n;
  final RankProgress rank;

  @override
  Widget build(BuildContext context) {
    return ScoolCard(
      child: Row(
        children: [
          Icon(rank.current.icon, size: 40, color: rank.current.color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.profileRankTitle,
                    style: context.text.bodySmall
                        ?.copyWith(color: context.scool.textMuted)),
                Text(rank.current.name, style: context.text.titleLarge),
                const SizedBox(height: 2),
                Text(
                  rank.isMax
                      ? l10n.profileRankMax
                      : l10n.profileRankToNext(rank.xpToNext, rank.next!.name),
                  style: context.text.bodySmall
                      ?.copyWith(color: context.scool.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgesCard extends StatelessWidget {
  const _BadgesCard({required this.l10n, required this.unlocked});
  final AppLocalizations l10n;
  final Set<String> unlocked;

  @override
  Widget build(BuildContext context) {
    final badges = kBadges.where((b) => unlocked.contains(b.id)).toList();
    return ScoolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.profileBadgesTitle, style: context.text.titleLarge),
              const Spacer(),
              Text(l10n.profileBadgesProgress(unlocked.length, kBadges.length),
                  style: context.text.bodySmall
                      ?.copyWith(color: context.scool.textMuted)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final b in badges)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor:
                          context.scool.xpGold.withValues(alpha: 0.15),
                      child: Icon(b.icon, color: context.scool.xpGold),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 72,
                      child: Text(b.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.l10n, required this.profile});
  final AppLocalizations l10n;
  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        StatPill(
            icon: Icons.local_fire_department_rounded,
            value: '${profile.streak ?? 0}',
            color: context.scool.streakFlame),
        StatPill(
            icon: Icons.checklist_rounded,
            value: '${profile.quizzesCompleted ?? 0}',
            color: context.colors.secondary),
        StatPill(
            icon: Icons.percent_rounded,
            value: l10n.profilePercent((profile.averageScore * 100).round()),
            color: context.scool.success),
        StatPill(
            icon: Icons.schedule_rounded,
            value: l10n.profileTimeMinutes(profile.totalMinutes),
            color: context.scool.legendary),
      ],
    );
  }
}
