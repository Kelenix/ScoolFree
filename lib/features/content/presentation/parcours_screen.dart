import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../features/premium/application/premium_controller.dart';
import '../../../features/progress/application/progress_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_illustration.dart';
import '../../../shared/widgets/mascot.dart';
import '../../../shared/widgets/primary_button.dart';
import '../application/content_providers.dart';
import '../domain/content_models.dart';
import 'module_start_sheet.dart';

/// État d'un nœud du parcours.
enum NodeStatus { completed, current, upcoming }

/// Libellé localisé d'un niveau à partir de son code.
String levelLabel(AppLocalizations l10n, String code) {
  switch (code) {
    case 'debutant':
      return l10n.levelDebutant;
    case 'intermediaire':
      return l10n.levelIntermediaire;
    case 'avance':
      return l10n.levelAvance;
    default:
      return code;
  }
}

/// Couleur d'accent par niveau (débutant vert, intermédiaire bleu, avancé violet).
Color _levelColor(BuildContext context, String code) {
  switch (code) {
    case 'intermediaire':
      return AppColors.secondary;
    case 'avance':
      return context.scool.legendary;
    default:
      return context.colors.primary;
  }
}

/// Écran « Mon parcours » — chemin d'apprentissage vertical façon jeu : niveaux
/// et modules disposés en zigzag, animés, tactiles.
class ParcoursScreen extends ConsumerWidget {
  const ParcoursScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final parcoursAsync = ref.watch(parcoursProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parcoursTitle),
        actions: [
          IconButton(
            tooltip: l10n.catalogueSwitch,
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () => context.pushNamed('catalogue'),
          ),
        ],
      ),
      body: SafeArea(
        child: parcoursAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _ErrorState(
            message: l10n.commonError,
            onRetry: () => ref.invalidate(parcoursProvider),
          ),
          data: (parcours) {
            if (parcours.isEmpty) {
              return _EmptyState(message: l10n.parcoursEmpty);
            }
            final completed =
                ref.watch(progressControllerProvider).completedModuleIds;
            final currentId = _firstUncompleted(parcours, completed);
            final isPremium = ref.watch(premiumProvider);
            return _PathView(
              parcours: parcours,
              l10n: l10n,
              completed: completed,
              currentId: currentId,
              isPremium: isPremium,
            );
          },
        ),
      ),
    );
  }
}

/// Premier module non terminé (dans l'ordre) → nœud « en cours ».
String? _firstUncompleted(Parcours parcours, Set<String> completed) {
  for (final level in parcours.levels) {
    for (final m in level.modules) {
      if (!completed.contains(m.id)) return m.id;
    }
  }
  return null;
}

class _PathView extends StatelessWidget {
  const _PathView({
    required this.parcours,
    required this.l10n,
    required this.completed,
    required this.currentId,
    required this.isPremium,
  });

  final Parcours parcours;
  final AppLocalizations l10n;
  final Set<String> completed;
  final String? currentId;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
      children: [
        for (final level in parcours.levels)
          if (level.modules.isNotEmpty)
            _LevelSection(
              level: level,
              color: _levelColor(context, level.code),
              l10n: l10n,
              completed: completed,
              currentId: currentId,
              // Gratuit : seuls les modules Débutant sont accessibles (INTAKE 3.1).
              locked: level.code != 'debutant' && !isPremium,
            ),
      ],
    );
  }
}

/// Section d'un niveau : fond légèrement teinté de la couleur du niveau
/// (uniquement derrière cette section), bannière puis chemin de modules.
class _LevelSection extends StatelessWidget {
  const _LevelSection({
    required this.level,
    required this.color,
    required this.l10n,
    required this.completed,
    required this.currentId,
    required this.locked,
  });

  final LevelWithModules level;
  final Color color;
  final AppLocalizations l10n;
  final Set<String> completed;
  final String? currentId;
  final bool locked;

  NodeStatus _statusOf(ModuleInfo m) {
    if (completed.contains(m.id)) return NodeStatus.completed;
    if (m.id == currentId) return NodeStatus.current;
    return NodeStatus.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // Lavis subtil de la couleur du niveau, contenu à cette section.
      color: color.withValues(alpha: 0.07),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        children: [
          _LevelBanner(
            title: levelLabel(l10n, level.code),
            subtitle: l10n.parcoursModuleCount(level.modules.length),
            color: color,
            locked: locked,
          ),
          const SizedBox(height: AppSpacing.xl),
          for (int i = 0; i < level.modules.length; i++) ...[
            _PathNode(
              module: level.modules[i],
              index: i,
              color: color,
              status: _statusOf(level.modules[i]),
              locked: locked,
            ),
            // Décorations ludiques entre les nœuds (coffre / mascotte robot).
            if ((i + 1) % 3 == 0 && i != level.modules.length - 1)
              _PathDeco(
                index: i,
                icon: (i ~/ 3).isEven
                    ? Icons.redeem_rounded
                    : Icons.smart_toy_rounded,
                color: color,
                unlocked: !locked &&
                    completed.contains(level.modules[i].id),
              ),
          ],
          // Trophée de fin de niveau (s'illumine quand tout est terminé).
          _LevelTrophy(
            color: color,
            unlocked: !locked &&
                level.modules.every((m) => completed.contains(m.id)),
          ),
        ],
      ),
    );
  }
}

/// Élément décoratif non interactif du chemin (coffre de récompense, mascotte).
class _PathDeco extends StatelessWidget {
  const _PathDeco({
    required this.index,
    required this.icon,
    required this.color,
    required this.unlocked,
  });

  final int index;
  final IconData icon;
  final Color color;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    // Décalé du côté opposé au nœud voisin pour habiller le chemin.
    final double dx = math.sin(index * 0.9) * -0.7;
    final Color tint = unlocked ? color : context.scool.textMuted;
    final bool isMascot = icon == Icons.smart_toy_rounded;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Align(
        alignment: Alignment(dx, 0),
        child: isMascot
            // Mascotte robot sur le chemin (grisée tant que non atteinte).
            ? Opacity(
                opacity: unlocked ? 1 : 0.35,
                child:
                    const Mascot(MascotPose.think, height: 76, animate: false),
              )
            : Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: unlocked ? 0.18 : 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    size: 30,
                    color: tint.withValues(alpha: unlocked ? 1 : 0.5)),
              ),
      ),
    );
  }
}

/// Trophée de fin de niveau : grisé tant que le niveau n'est pas terminé.
class _LevelTrophy extends StatelessWidget {
  const _LevelTrophy({required this.color, required this.unlocked});

  final Color color;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final Color tint = unlocked ? color : context.scool.textMuted;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: unlocked ? 0.20 : 0.10),
              shape: BoxShape.circle,
              border: Border.all(
                  color: tint.withValues(alpha: unlocked ? 0.8 : 0.3),
                  width: 3),
            ),
            child: Icon(Icons.emoji_events_rounded,
                size: 36, color: tint.withValues(alpha: unlocked ? 1 : 0.45)),
          ),
        ],
      ),
    );
  }
}

class _LevelBanner extends StatelessWidget {
  const _LevelBanner({
    required this.title,
    required this.subtitle,
    required this.color,
    this.locked = false,
  });

  final String title;
  final String subtitle;
  final Color color;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.card,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(locked ? Icons.lock_rounded : Icons.school_rounded,
              color: Colors.white),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: context.text.titleLarge?.copyWith(color: Colors.white)),
                Text(subtitle,
                    style: context.text.bodySmall
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
              ],
            ),
          ),
          if (locked)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(AppLocalizations.of(context).premiumBadge,
                  style: context.text.labelLarge?.copyWith(color: Colors.white)),
            ),
        ],
      ),
    );
  }
}

/// Nœud du chemin : bouton circulaire « 3D » décalé horizontalement (zigzag),
/// avec le numéro du module et son titre dessous.
class _PathNode extends StatelessWidget {
  const _PathNode({
    required this.module,
    required this.index,
    required this.color,
    required this.status,
    required this.locked,
  });

  final ModuleInfo module;
  final int index;
  final Color color;
  final NodeStatus status;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    // Décalage sinusoïdal pour l'effet de chemin ondulant.
    final double dx = math.sin(index * 0.9) * 0.55;
    final Color base = color;
    final Color shade = HSLColor.fromColor(base)
        .withLightness(
            (HSLColor.fromColor(base).lightness - 0.14).clamp(0.0, 1.0))
        .toColor();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Align(
        alignment: Alignment(dx, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _NodeButton(
              number: module.sortOrder,
              base: base,
              shade: shade,
              status: status,
              locked: locked,
              onTap: () {
                if (locked) {
                  // Niveau réservé Premium → paywall.
                  context.pushNamed('premium');
                } else if (status == NodeStatus.upcoming) {
                  // Progression séquentielle : terminer le module précédent.
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                        content: Text(AppLocalizations.of(context)
                            .parcoursNodeLocked)));
                } else {
                  showModuleStartSheet(context, module);
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: 140,
              child: Text(
                module.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: status == NodeStatus.upcoming
                      ? context.scool.textMuted
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NodeButton extends StatefulWidget {
  const _NodeButton({
    required this.number,
    required this.base,
    required this.shade,
    required this.status,
    required this.locked,
    required this.onTap,
  });

  final int number;
  final Color base;
  final Color shade;
  final NodeStatus status;
  final bool locked;
  final VoidCallback onTap;

  @override
  State<_NodeButton> createState() => _NodeButtonState();
}

class _NodeButtonState extends State<_NodeButton> {
  bool _pressed = false;
  static const double _size = 68;
  static const double _depth = 6;

  @override
  Widget build(BuildContext context) {
    final bool locked = widget.locked;
    final bool upcoming = widget.status == NodeStatus.upcoming;
    final bool current = !locked && widget.status == NodeStatus.current;
    final bool completed = !locked && widget.status == NodeStatus.completed;

    // Verrouillé ou « à venir » → atténué ; sinon pleine couleur.
    final bool dim = locked || upcoming;
    final Color base =
        dim ? widget.base.withValues(alpha: 0.45) : widget.base;
    final Color shade =
        dim ? widget.shade.withValues(alpha: 0.45) : widget.shade;

    final Widget face = locked
        ? const Icon(Icons.lock_rounded, color: Colors.white, size: 28)
        : completed
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 30)
            : current
                ? const Icon(Icons.star_rounded, color: Colors.white, size: 32)
                // À venir : étoile éteinte (progression séquentielle).
                : const Icon(Icons.star_rounded, color: Colors.white70, size: 28);

    return Semantics(
      button: true,
      label: 'Module ${widget.number}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: SizedBox(
          // Anneau de mise en avant pour le nœud « en cours ».
          width: _size + (current ? 16 : 0),
          height: _size + _depth + (current ? 16 : 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (current)
                Container(
                  width: _size + 16,
                  height: _size + 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: widget.base.withValues(alpha: 0.4), width: 4),
                  ),
                ),
              SizedBox(
                width: _size,
                height: _size + _depth,
                child: Stack(
                  children: [
                    Positioned(
                      top: _depth,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: _size,
                        decoration:
                            BoxDecoration(color: shade, shape: BoxShape.circle),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 60),
                      top: _pressed ? _depth : 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: _size,
                        decoration:
                            BoxDecoration(color: base, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: face,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIllustration('empty_content', height: 140),
            const SizedBox(height: AppSpacing.md),
            Text(message,
                textAlign: TextAlign.center, style: context.text.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIllustration('error_network', height: 140),
            const SizedBox(height: AppSpacing.md),
            Text(message,
                textAlign: TextAlign.center, style: context.text.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(label: l10n.commonRetry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
