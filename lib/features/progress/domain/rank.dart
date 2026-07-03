import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Rang basé sur l'XP total (INTAKE 2.2). Progression Bronze → Maître.
/// (Noms en français, à localiser lors de l'activation multilingue.)
class Rank {
  const Rank({
    required this.name,
    required this.minXp,
    required this.icon,
    required this.color,
  });

  final String name;
  final int minXp;
  final IconData icon;
  final Color color;
}

const List<Rank> kRanks = [
  Rank(name: 'Bronze', minXp: 0, icon: Icons.shield_rounded, color: Color(0xFFCD7F32)),
  Rank(name: 'Argent', minXp: 100, icon: Icons.shield_rounded, color: Color(0xFF9EA7AD)),
  Rank(name: 'Or', minXp: 300, icon: Icons.workspace_premium_rounded, color: AppColors.xpGold),
  Rank(name: 'Platine', minXp: 700, icon: Icons.workspace_premium_rounded, color: Color(0xFF4FC3C7)),
  Rank(name: 'Diamant', minXp: 1500, icon: Icons.diamond_rounded, color: AppColors.secondary),
  Rank(name: 'Maître', minXp: 3000, icon: Icons.military_tech_rounded, color: AppColors.legendary),
];

/// Rang courant, rang suivant (null si maximal) et progression (0..1) vers lui.
class RankProgress {
  const RankProgress({
    required this.current,
    required this.next,
    required this.progress,
    required this.xpToNext,
  });

  final Rank current;
  final Rank? next;
  final double progress;
  final int xpToNext;

  bool get isMax => next == null;
}

RankProgress rankForXp(int xp) {
  var currentIndex = 0;
  for (var i = 0; i < kRanks.length; i++) {
    if (xp >= kRanks[i].minXp) currentIndex = i;
  }
  final current = kRanks[currentIndex];
  final next = currentIndex + 1 < kRanks.length ? kRanks[currentIndex + 1] : null;
  if (next == null) {
    return RankProgress(current: current, next: null, progress: 1, xpToNext: 0);
  }
  final span = next.minXp - current.minXp;
  final done = xp - current.minXp;
  return RankProgress(
    current: current,
    next: next,
    progress: span <= 0 ? 0 : (done / span).clamp(0.0, 1.0),
    xpToNext: (next.minXp - xp).clamp(0, next.minXp),
  );
}
