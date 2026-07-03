import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Ligues hebdomadaires (INTAKE 2.4). En dev mono-utilisateur, les concurrents
/// sont **simulés de façon déterministe** (par semaine + ligue) ; à remplacer par
/// un vrai classement serveur quand l'auth multi-utilisateurs sera branchée.
class League {
  const League({required this.name, required this.color, required this.icon});
  final String name;
  final Color color;
  final IconData icon;
}

const List<League> kLeagues = [
  League(name: 'Bronze', color: Color(0xFFCD7F32), icon: Icons.shield_rounded),
  League(name: 'Argent', color: Color(0xFF9EA7AD), icon: Icons.shield_rounded),
  League(name: 'Or', color: AppColors.xpGold, icon: Icons.workspace_premium_rounded),
  League(name: 'Diamant', color: AppColors.secondary, icon: Icons.diamond_rounded),
  League(name: 'Maître', color: AppColors.legendary, icon: Icons.military_tech_rounded),
];

const int kPromoteZone = 3; // top 3 montent
const int kDemoteZone = 3; // 3 derniers descendent
const int kLeagueSize = 30;

class Competitor {
  const Competitor({required this.name, required this.xp, this.isUser = false});
  final String name;
  final int xp;
  final bool isUser;
}

const List<String> _botNames = [
  'Aïcha', 'Kwame', 'Léa', 'Moussa', 'Chloé', 'Ibrahim', 'Fatou', 'Yann',
  'Awa', 'Diego', 'Ngozi', 'Sofia', 'Kofi', 'Inès', 'Thabo', 'Mei',
  'Oumar', 'Lucas', 'Amara', 'Nadia', 'Tariq', 'Elena', 'Sékou', 'Priya',
  'Zoé', 'Malik', 'Hana', 'Cheick',
];

/// Classement déterministe de la semaine pour une ligue donnée (utilisateur inclus).
List<Competitor> weeklyStandings({
  required int weekSeed,
  required int tierIndex,
  required int userXp,
  int count = kLeagueSize,
}) {
  final rng = Random(weekSeed * 131 + tierIndex * 17 + 3);
  final maxBot = 120 + tierIndex * 90; // les ligues élevées marquent plus
  final competitors = <Competitor>[
    for (var i = 0; i < count - 1; i++)
      Competitor(
        name: _botNames[rng.nextInt(_botNames.length)],
        xp: rng.nextInt(maxBot),
      ),
    Competitor(name: 'Toi', xp: userXp, isUser: true),
  ];
  competitors.sort((a, b) => b.xp.compareTo(a.xp));
  return competitors;
}

/// Zone de promotion (+1) / relégation (-1) selon le rang final (0-indexé).
int tierDelta(int rank, int count) {
  if (rank < kPromoteZone) return 1;
  if (rank >= count - kDemoteZone) return -1;
  return 0;
}

int applyTierDelta(int tierIndex, int delta) =>
    (tierIndex + delta).clamp(0, kLeagues.length - 1);
