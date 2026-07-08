import '../../progress/domain/progress_state.dart';

/// Profil public d'un utilisateur, tel que renvoyé par la RPC
/// `get_public_profile` (contrôle de visibilité déjà appliqué côté serveur :
/// une valeur nulle = section masquée par son propriétaire).
///
/// Modèle pur (aucune dépendance Flutter/Supabase) → testable en isolation.
class PublicProfile {
  const PublicProfile({
    required this.displayName,
    required this.code,
    this.avatarUrl,
    this.memberSince,
    this.showParcours = false,
    this.showBadges = false,
    this.showRank = false,
    this.showStats = false,
    this.totalXp,
    this.streak,
    this.quizzesCompleted,
    this.perfectQuizzes,
    this.totalCorrect,
    this.totalAnswered,
    this.totalSeconds,
    this.completedCount,
    this.professionName,
  });

  final String displayName;
  final String code;
  final String? avatarUrl;
  final DateTime? memberSince;

  final bool showParcours;
  final bool showBadges;
  final bool showRank;
  final bool showStats;

  final int? totalXp;
  final int? streak;
  final int? quizzesCompleted;
  final int? perfectQuizzes;
  final int? totalCorrect;
  final int? totalAnswered;
  final int? totalSeconds;
  final int? completedCount;
  final String? professionName;

  static int? _int(Object? v) => (v as num?)?.toInt();

  factory PublicProfile.fromRpc(Map<String, dynamic> j) {
    final since = j['member_since'];
    return PublicProfile(
      displayName: (j['display_name'] as String?)?.trim().isNotEmpty == true
          ? (j['display_name'] as String).trim()
          : ProgressState.defaultDisplayName,
      code: j['public_code'] as String? ?? '',
      avatarUrl: j['avatar_url'] as String?,
      memberSince: since is String ? DateTime.tryParse(since)?.toLocal() : null,
      showParcours: j['show_parcours'] as bool? ?? false,
      showBadges: j['show_badges'] as bool? ?? false,
      showRank: j['show_rank'] as bool? ?? false,
      showStats: j['show_stats'] as bool? ?? false,
      totalXp: _int(j['total_xp']),
      streak: _int(j['streak']),
      quizzesCompleted: _int(j['quizzes_completed']),
      perfectQuizzes: _int(j['perfect_quizzes']),
      totalCorrect: _int(j['total_correct']),
      totalAnswered: _int(j['total_answered']),
      totalSeconds: _int(j['total_seconds']),
      completedCount: _int(j['completed_count']),
      professionName: j['profession_name'] as String?,
    );
  }

  /// Au moins une section est visible (sinon l'écran n'affiche que l'en-tête).
  bool get hasAnySection => showParcours || showBadges || showRank || showStats;

  /// Score moyen (0..1) sur les réponses, si les stats sont exposées.
  double get averageScore {
    final answered = totalAnswered ?? 0;
    return answered == 0 ? 0 : (totalCorrect ?? 0) / answered;
  }

  int get totalMinutes => (totalSeconds ?? 0) ~/ 60;

  /// Reconstruit un [ProgressState] minimal pour réutiliser la logique existante
  /// de rang (`rankForXp`) et de badges (`evaluateBadges`) sans la dupliquer.
  /// Les modules terminés ne sont connus qu'en nombre → ensemble synthétique
  /// (seule la cardinalité compte pour l'évaluation des badges).
  ProgressState asProgressState() => ProgressState(
        totalXp: totalXp ?? 0,
        streak: streak ?? 0,
        secondsToday: 0,
        goalMinutes: 0,
        quizzesCompleted: quizzesCompleted ?? 0,
        perfectQuizzes: perfectQuizzes ?? 0,
        totalCorrect: totalCorrect ?? 0,
        totalAnswered: totalAnswered ?? 0,
        totalSeconds: totalSeconds ?? 0,
        completedModuleIds: {
          for (var i = 0; i < (completedCount ?? 0); i++) 'm$i',
        },
      );
}
