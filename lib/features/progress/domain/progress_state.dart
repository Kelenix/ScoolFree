// État de progression de l'utilisateur (streak, XP, stats, historique) et
// logique pure de mise à jour du streak (testable sans stockage).

/// Résumé d'un quiz terminé, pour l'historique du profil.
class QuizRecord {
  const QuizRecord({
    required this.title,
    required this.correct,
    required this.total,
    required this.dateMs,
  });

  final String title;
  final int correct;
  final int total;
  final int dateMs;

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(dateMs);

  Map<String, dynamic> toJson() =>
      {'t': title, 'c': correct, 'n': total, 'd': dateMs};

  factory QuizRecord.fromJson(Map<String, dynamic> j) => QuizRecord(
        title: j['t'] as String? ?? '',
        correct: (j['c'] as num?)?.toInt() ?? 0,
        total: (j['n'] as num?)?.toInt() ?? 0,
        dateMs: (j['d'] as num?)?.toInt() ?? 0,
      );
}

class ProgressState {
  /// Nom par défaut tant que l'utilisateur (ou son compte) n'en a pas fourni.
  static const defaultDisplayName = 'Apprenant';

  const ProgressState({
    required this.totalXp,
    required this.streak,
    required this.secondsToday,
    required this.goalMinutes,
    this.lastModuleId,
    this.lastModuleTitle,
    this.displayName = defaultDisplayName,
    this.quizzesCompleted = 0,
    this.perfectQuizzes = 0,
    this.totalCorrect = 0,
    this.totalAnswered = 0,
    this.totalSeconds = 0,
    this.firstLaunchMs = 0,
    this.streakFreezes = 0,
    this.weeklyXp = 0,
    this.lastWeekXp = 0,
    this.history = const [],
    this.completedModuleIds = const {},
  });

  final int totalXp;
  final int streak;
  final int secondsToday;
  final int goalMinutes;
  final String? lastModuleId;
  final String? lastModuleTitle;
  final String displayName;
  final int quizzesCompleted;
  final int perfectQuizzes;
  final int totalCorrect;
  final int totalAnswered;
  final int totalSeconds;
  final int firstLaunchMs;

  /// Protections de série disponibles (Streak Freeze, INTAKE 2.1).
  final int streakFreezes;

  /// XP de la semaine en cours (pour la ligue) et de la semaine précédente.
  final int weeklyXp;
  final int lastWeekXp;
  final List<QuizRecord> history;
  final Set<String> completedModuleIds;

  int get minutesToday => secondsToday ~/ 60;
  double get dailyProgress =>
      goalMinutes <= 0 ? 0 : (minutesToday / goalMinutes).clamp(0.0, 1.0);
  /// Module à reprendre sur l'accueil : le dernier module ouvert, **mais seulement
  /// s'il n'est pas déjà terminé**. Une fois le module fini (ou si aucun n'a été
  /// ouvert), l'accueil renvoie vers l'onglet Parcours pour reprendre au module
  /// suivant débloqué, au lieu de rejouer un module déjà validé.
  String? get resumeModuleId =>
      (lastModuleId != null && !completedModuleIds.contains(lastModuleId))
          ? lastModuleId
          : null;
  bool get hasResume => resumeModuleId != null;

  int get totalMinutes => totalSeconds ~/ 60;

  /// Score moyen (0..1) sur toutes les réponses.
  double get averageScore =>
      totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;

  int get completedModuleCount => completedModuleIds.length;

  DateTime? get registrationDate => firstLaunchMs == 0
      ? null
      : DateTime.fromMillisecondsSinceEpoch(firstLaunchMs);
}

/// Met à jour le streak selon la dernière date d'activité (jour civil).
/// - même jour → inchangé ; - veille → +1 ;
/// - **un seul** jour manqué avec une protection dispo → série sauvée (−1 protection) ;
/// - sinon (trou ≥ 2 jours sans protection, ou premier jour) → remise à 1.
({int streak, DateTime lastActive, int freezesConsumed}) updateStreak({
  required int currentStreak,
  DateTime? lastActive,
  required DateTime now,
  int freezes = 0,
}) {
  final today = DateTime(now.year, now.month, now.day);
  if (lastActive == null) {
    return (streak: 1, lastActive: today, freezesConsumed: 0);
  }

  final last = DateTime(lastActive.year, lastActive.month, lastActive.day);
  final diffDays = today.difference(last).inDays;

  if (diffDays == 0) {
    return (streak: currentStreak, lastActive: today, freezesConsumed: 0);
  }
  if (diffDays == 1) {
    return (streak: currentStreak + 1, lastActive: today, freezesConsumed: 0);
  }
  if (diffDays == 2 && freezes > 0) {
    // Un jour manqué, couvert par une protection : la série continue.
    return (streak: currentStreak + 1, lastActive: today, freezesConsumed: 1);
  }
  return (streak: 1, lastActive: today, freezesConsumed: 0);
}
