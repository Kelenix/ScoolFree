// Défi hebdomadaire : index de semaine stable (change chaque semaine) servant de
// graine déterministe pour le tirage des questions.

const int kChallengeQuestionCount = 20;

/// Nombre de semaines écoulées depuis l'epoch (index stable par semaine civile).
int currentWeekIndex(DateTime now) {
  final today = DateTime.utc(now.year, now.month, now.day);
  return today.difference(DateTime.utc(1970)).inDays ~/ 7;
}

String weekKeyFor(int index) => 'W$index';
