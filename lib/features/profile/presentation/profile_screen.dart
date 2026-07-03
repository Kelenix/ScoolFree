import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/local/onboarding_store.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../features/auth/application/auth_controller.dart';
import '../../../features/badges/application/badge_controller.dart';
import '../../../features/badges/domain/badge.dart';
import '../../../features/content/application/content_providers.dart';
import '../../../features/content/presentation/parcours_screen.dart' show levelLabel;
import '../../../features/progress/application/progress_controller.dart';
import '../../../features/progress/domain/progress_state.dart';
import '../../../features/progress/domain/rank.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/scool_card.dart';
import '../../../shared/widgets/scool_progress_bar.dart';
import '../../share/share_card.dart';
import '../../share/share_sheet.dart';

String _fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Profil : identité, progression globale, statistiques et historique des quiz.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progress = ref.watch(progressControllerProvider);
    final levelCode =
        ref.watch(onboardingStoreProvider).startingLevelCode ?? 'debutant';

    final parcours = ref.watch(parcoursProvider).value;
    final totalModules =
        parcours?.levels.fold<int>(0, (a, l) => a + l.modules.length) ?? 0;
    final done = progress.completedModuleCount;
    final globalProgress =
        totalModules > 0 ? (done / totalModules).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          IconButton(
            tooltip: l10n.profileShare,
            icon: const Icon(Icons.share_rounded),
            onPressed: () => showShareSheet(
              context,
              ShareCardData(
                icon: Icons.local_fire_department_rounded,
                headline: l10n.shareStreakHeadline(progress.streak),
                subline: l10n.shareSubline,
                accent: context.scool.streakFlame,
              ),
              message: l10n.shareMessage,
            ),
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.pushNamed('settings'),
          ),
          IconButton(
            tooltip: l10n.authSignOut,
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            _IdentityCard(
              name: progress.displayName,
              registrationDate: progress.registrationDate,
              l10n: l10n,
            ),
            const SizedBox(height: AppSpacing.lg),
            _RankCard(l10n: l10n, rank: rankForXp(progress.totalXp)),
            const SizedBox(height: AppSpacing.lg),
            _StreakFreezeCard(l10n: l10n, count: progress.streakFreezes),
            const SizedBox(height: AppSpacing.lg),
            _ProgressCard(
              l10n: l10n,
              value: globalProgress,
              done: done,
              total: totalModules,
              levelLabel: levelLabel(l10n, levelCode),
            ),
            const SizedBox(height: AppSpacing.lg),
            _StatsGrid(l10n: l10n, progress: progress),
            const SizedBox(height: AppSpacing.xl),
            _BadgesSection(l10n: l10n, unlocked: ref.watch(badgeControllerProvider)),
            const SizedBox(height: AppSpacing.xl),
            Text(l10n.profileHistoryTitle, style: context.text.titleLarge),
            const SizedBox(height: AppSpacing.md),
            if (progress.history.isEmpty)
              Text(l10n.profileHistoryEmpty,
                  style: context.text.bodyMedium
                      ?.copyWith(color: context.scool.textMuted))
            else
              for (final r in progress.history) ...[
                _HistoryRow(record: r),
                const SizedBox(height: AppSpacing.sm),
              ],
          ],
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard(
      {required this.name, required this.registrationDate, required this.l10n});
  final String name;
  final DateTime? registrationDate;
  final AppLocalizations l10n;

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
                Text(name, style: context.text.titleLarge),
                if (registrationDate != null) ...[
                  const SizedBox(height: 2),
                  Text(l10n.profileMemberSince(_fmtDate(registrationDate!)),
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.l10n,
    required this.value,
    required this.done,
    required this.total,
    required this.levelLabel,
  });

  final AppLocalizations l10n;
  final double value;
  final int done;
  final int total;
  final String levelLabel;

  @override
  Widget build(BuildContext context) {
    return ScoolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.profileGlobalProgress, style: context.text.titleLarge),
              const Spacer(),
              Text(l10n.profilePercent((value * 100).round()),
                  style: context.text.titleMedium
                      ?.copyWith(color: context.colors.primary)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ScoolProgressBar(value: value),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.profileModulesDone(done, total),
              style: context.text.bodySmall
                  ?.copyWith(color: context.scool.textMuted)),
          const Divider(height: AppSpacing.xl),
          Row(
            children: [
              Icon(Icons.stairs_rounded, color: context.scool.legendary),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.profileCurrentLevel,
                  style: context.text.bodyMedium
                      ?.copyWith(color: context.scool.textMuted)),
              const Spacer(),
              Text(levelLabel,
                  style: context.text.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.l10n, required this.progress});
  final AppLocalizations l10n;
  final ProgressState progress;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _StatData(Icons.bolt, context.scool.xpGold, '${progress.totalXp}',
          l10n.profileStatXp),
      _StatData(Icons.local_fire_department, context.scool.streakFlame,
          '${progress.streak}', l10n.profileStatStreak),
      _StatData(Icons.checklist_rounded, context.colors.secondary,
          '${progress.quizzesCompleted}', l10n.profileStatQuizzes),
      _StatData(Icons.percent_rounded, context.scool.success,
          l10n.profilePercent((progress.averageScore * 100).round()),
          l10n.profileStatAvgScore),
      _StatData(Icons.schedule_rounded, context.scool.legendary,
          l10n.profileTimeMinutes(progress.totalMinutes),
          l10n.profileStatTime),
    ];
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [for (final t in tiles) _StatTile(data: t)],
    );
  }
}

class _StatData {
  _StatData(this.icon, this.color, this.value, this.label);
  final IconData icon;
  final Color color;
  final String value;
  final String label;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.data});
  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.of(context).size.width - AppSpacing.lg * 2 - AppSpacing.md) / 2;
    return SizedBox(
      width: width,
      child: ScoolCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(data.icon, color: data.color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.value,
                      style: context.text.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(data.label,
                      style: context.text.bodySmall
                          ?.copyWith(color: context.scool.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakFreezeCard extends StatelessWidget {
  const _StreakFreezeCard({required this.l10n, required this.count});
  final AppLocalizations l10n;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.secondary;
    return ScoolCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.ac_unit_rounded, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.profileStreakFreezeTitle,
                    style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(l10n.profileStreakFreezeBody,
                    style: context.text.bodySmall
                        ?.copyWith(color: context.scool.textMuted)),
              ],
            ),
          ),
          Text(l10n.profileStreakFreezeCount(count),
              style: context.text.titleMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w800)),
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
    final color = rank.current.color;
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
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(rank.current.icon, color: color, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.profileRankTitle,
                      style: context.text.bodySmall
                          ?.copyWith(color: context.scool.textMuted)),
                  Text(rank.current.name,
                      style: context.text.titleLarge
                          ?.copyWith(color: color, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ScoolProgressBar(value: rank.progress, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text(
            rank.isMax
                ? l10n.profileRankMax
                : l10n.profileRankToNext(rank.xpToNext, rank.next!.name),
            style: context.text.bodySmall
                ?.copyWith(color: context.scool.textMuted),
          ),
        ],
      ),
    );
  }
}

class _BadgesSection extends StatelessWidget {
  const _BadgesSection({required this.l10n, required this.unlocked});
  final AppLocalizations l10n;
  final Set<String> unlocked;

  @override
  Widget build(BuildContext context) {
    return Column(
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
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            for (final b in kBadges)
              _BadgeChip(badge: b, earned: unlocked.contains(b.id)),
          ],
        ),
      ],
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.badge, required this.earned});
  final ScoolBadge badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final Color color =
        earned ? context.scool.legendary : context.scool.textMuted;
    return Tooltip(
      message: badge.description,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withValues(alpha: earned ? 0.15 : 0.08),
                shape: BoxShape.circle,
                border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
              ),
              child: Icon(earned ? badge.icon : Icons.lock_rounded,
                  color: color, size: 28),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(badge.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: earned ? null : context.scool.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.record});
  final QuizRecord record;

  @override
  Widget build(BuildContext context) {
    final bool good = record.total > 0 && record.correct / record.total >= 0.6;
    final Color accent = good ? context.scool.success : context.scool.danger;
    return ScoolCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(good ? Icons.check_circle_rounded : Icons.error_rounded,
              color: accent),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(_fmtDate(record.date),
                    style: context.text.bodySmall
                        ?.copyWith(color: context.scool.textMuted)),
              ],
            ),
          ),
          Text('${record.correct}/${record.total}',
              style: context.text.titleMedium?.copyWith(color: accent)),
        ],
      ),
    );
  }
}
