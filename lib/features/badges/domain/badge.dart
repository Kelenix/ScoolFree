import 'package:flutter/material.dart';

import '../../progress/domain/progress_state.dart';

/// Un succès/badge : condition d'obtention évaluée à partir de la progression.
/// (Textes en français, à localiser lors de l'activation multilingue.)
class ScoolBadge {
  const ScoolBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.isMet,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final bool Function(ProgressState) isMet;
}

final List<ScoolBadge> kBadges = [
  ScoolBadge(
    id: 'premiers-pas',
    name: 'Premiers pas',
    description: 'Termine ton premier quiz',
    icon: Icons.flag_rounded,
    isMet: (p) => p.quizzesCompleted >= 1,
  ),
  ScoolBadge(
    id: 'perfectionniste',
    name: 'Perfectionniste',
    description: 'Obtiens 100 % à un quiz',
    icon: Icons.workspace_premium_rounded,
    isMet: (p) => p.perfectQuizzes >= 1,
  ),
  ScoolBadge(
    id: 'sur-la-lancee',
    name: 'Sur la lancée',
    description: 'Atteins une série de 7 jours',
    icon: Icons.local_fire_department_rounded,
    isMet: (p) => p.streak >= 7,
  ),
  ScoolBadge(
    id: 'machine-de-guerre',
    name: 'Machine de guerre',
    description: 'Atteins une série de 30 jours',
    icon: Icons.military_tech_rounded,
    isMet: (p) => p.streak >= 30,
  ),
  ScoolBadge(
    id: 'marathonien',
    name: 'Marathonien',
    description: 'Termine 10 quiz',
    icon: Icons.directions_run_rounded,
    isMet: (p) => p.quizzesCompleted >= 10,
  ),
  ScoolBadge(
    id: 'erudit',
    name: 'Érudit',
    description: 'Atteins 500 XP',
    icon: Icons.auto_stories_rounded,
    isMet: (p) => p.totalXp >= 500,
  ),
  ScoolBadge(
    id: 'explorateur',
    name: 'Explorateur',
    description: 'Termine 5 modules',
    icon: Icons.explore_rounded,
    isMet: (p) => p.completedModuleCount >= 5,
  ),
  ScoolBadge(
    id: 'cerveau-dacier',
    name: 'Cerveau d\'acier',
    description: 'Réponds à 100 questions',
    icon: Icons.psychology_rounded,
    isMet: (p) => p.totalAnswered >= 100,
  ),
];

/// Ids des badges dont la condition est remplie pour la progression donnée.
Set<String> evaluateBadges(ProgressState p) =>
    {for (final b in kBadges) if (b.isMet(p)) b.id};
