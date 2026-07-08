import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/local/onboarding_store.dart';
import '../domain/progress_state.dart';

/// Persistance locale de la progression et des statistiques (XP, streak, temps,
/// quiz complétés, score, historique, modules terminés). Source de vérité locale
/// en MVP ; synchro serveur en durcissement.
class ProgressService {
  ProgressService(this._prefs);
  final SharedPreferences _prefs;

  static const _kXp = 'progress.totalXp';
  static const _kStreak = 'progress.streak';
  static const _kLastActive = 'progress.lastActiveMs';
  static const _kSeconds = 'progress.secondsToday';
  static const _kDay = 'progress.dayKey';
  static const _kModuleId = 'progress.lastModuleId';
  static const _kModuleTitle = 'progress.lastModuleTitle';
  static const _kName = 'progress.displayName';
  static const _kQuizzes = 'progress.quizzesCompleted';
  static const _kPerfect = 'progress.perfectQuizzes';
  static const _kCorrect = 'progress.totalCorrect';
  static const _kAnswered = 'progress.totalAnswered';
  static const _kTotalSeconds = 'progress.totalSeconds';
  static const _kFirstLaunch = 'progress.firstLaunchMs';
  static const _kFreezes = 'progress.streakFreezes';
  static const _kWeeklyXp = 'progress.weeklyXp';
  static const _kWeekIdx = 'progress.weekIndex';
  static const _kLastWeekXp = 'progress.lastWeekXp';
  static const _kHistory = 'progress.history';

  /// Protections de série offertes au premier lancement (Premium en fournira plus).
  static const _initialFreezes = 2;
  static const _kCompleted = 'progress.completedModules';

  static const _historyMax = 30;

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// Index de semaine (semaines écoulées depuis l'epoch) — stable par semaine.
  static int _weekIndex(DateTime now) =>
      DateTime.utc(now.year, now.month, now.day)
          .difference(DateTime.utc(1970))
          .inDays ~/
      7;

  ProgressState load({required int goalMinutes, DateTime? now}) {
    now ??= DateTime.now();

    // Réinitialise le compteur du jour si on a changé de journée.
    var seconds = _prefs.getInt(_kSeconds) ?? 0;
    if (_prefs.getString(_kDay) != _dayKey(now)) {
      seconds = 0;
      _prefs.setInt(_kSeconds, 0);
      _prefs.setString(_kDay, _dayKey(now));
    }
    // Date d'inscription = premier lancement.
    var firstLaunch = _prefs.getInt(_kFirstLaunch) ?? 0;
    if (firstLaunch == 0) {
      firstLaunch = now.millisecondsSinceEpoch;
      _prefs.setInt(_kFirstLaunch, firstLaunch);
    }

    // Réinitialise l'XP hebdo au changement de semaine (garde la semaine passée).
    var weeklyXp = _prefs.getInt(_kWeeklyXp) ?? 0;
    var lastWeekXp = _prefs.getInt(_kLastWeekXp) ?? 0;
    final storedWeek = _prefs.getInt(_kWeekIdx);
    final currentWeek = _weekIndex(now);
    if (storedWeek != currentWeek) {
      if (storedWeek != null) {
        lastWeekXp = weeklyXp;
        _prefs.setInt(_kLastWeekXp, lastWeekXp);
      }
      weeklyXp = 0;
      _prefs.setInt(_kWeeklyXp, 0);
      _prefs.setInt(_kWeekIdx, currentWeek);
    }

    return ProgressState(
      totalXp: _prefs.getInt(_kXp) ?? 0,
      streak: _prefs.getInt(_kStreak) ?? 0,
      secondsToday: seconds,
      goalMinutes: goalMinutes,
      lastModuleId: _prefs.getString(_kModuleId),
      lastModuleTitle: _prefs.getString(_kModuleTitle),
      displayName:
          _prefs.getString(_kName) ?? ProgressState.defaultDisplayName,
      quizzesCompleted: _prefs.getInt(_kQuizzes) ?? 0,
      perfectQuizzes: _prefs.getInt(_kPerfect) ?? 0,
      totalCorrect: _prefs.getInt(_kCorrect) ?? 0,
      totalAnswered: _prefs.getInt(_kAnswered) ?? 0,
      totalSeconds: _prefs.getInt(_kTotalSeconds) ?? 0,
      firstLaunchMs: firstLaunch,
      streakFreezes: _prefs.getInt(_kFreezes) ?? _initialFreezes,
      weeklyXp: weeklyXp,
      lastWeekXp: lastWeekXp,
      history: _loadHistory(),
      completedModuleIds: _loadCompleted(),
    );
  }

  List<QuizRecord> _loadHistory() {
    final raw = _prefs.getString(_kHistory);
    if (raw == null || raw.isEmpty) return const [];
    return (jsonDecode(raw) as List)
        .map((e) => QuizRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Set<String> _loadCompleted() {
    final raw = _prefs.getString(_kCompleted);
    if (raw == null || raw.isEmpty) return {};
    return (jsonDecode(raw) as List).map((e) => e as String).toSet();
  }

  /// Enregistre un quiz terminé et met à jour toutes les statistiques.
  ProgressState recordQuiz({
    required int xp,
    required int correct,
    required int total,
    required int seconds,
    required int goalMinutes,
    String? moduleId,
    String? moduleTitle,
    bool isReview = false,
    DateTime? now,
  }) {
    now ??= DateTime.now();
    final current = load(goalMinutes: goalMinutes, now: now);

    // Streak
    final lastActiveMs = _prefs.getInt(_kLastActive);
    final lastActive = lastActiveMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
    final freezes = _prefs.getInt(_kFreezes) ?? _initialFreezes;
    final s = updateStreak(
      currentStreak: current.streak,
      lastActive: lastActive,
      now: now,
      freezes: freezes,
    );
    if (s.freezesConsumed > 0) {
      _prefs.setInt(_kFreezes, (freezes - s.freezesConsumed).clamp(0, 999));
    }

    // Historique (le plus récent en tête, limité).
    final history = [
      QuizRecord(
        title: moduleTitle?.isNotEmpty == true
            ? moduleTitle!
            : (isReview ? 'Révision' : 'Quiz'),
        correct: correct,
        total: total,
        dateMs: now.millisecondsSinceEpoch,
      ),
      ...current.history,
    ].take(_historyMax).toList();

    // Modules terminés (hors révision).
    final completed = {...current.completedModuleIds};
    if (!isReview && moduleId != null) completed.add(moduleId);

    _prefs.setInt(_kXp, current.totalXp + xp);
    _prefs.setInt(_kWeeklyXp, current.weeklyXp + xp);
    _prefs.setInt(_kStreak, s.streak);
    _prefs.setInt(_kLastActive, s.lastActive.millisecondsSinceEpoch);
    _prefs.setInt(_kSeconds, current.secondsToday + seconds);
    _prefs.setInt(_kTotalSeconds, current.totalSeconds + seconds);
    _prefs.setInt(_kQuizzes, current.quizzesCompleted + 1);
    if (total > 0 && correct == total) {
      _prefs.setInt(_kPerfect, current.perfectQuizzes + 1);
    }
    _prefs.setInt(_kCorrect, current.totalCorrect + correct);
    _prefs.setInt(_kAnswered, current.totalAnswered + total);
    _prefs.setString(_kDay, _dayKey(now));
    _prefs.setString(
        _kHistory, jsonEncode(history.map((h) => h.toJson()).toList()));
    _prefs.setString(_kCompleted, jsonEncode(completed.toList()));

    return load(goalMinutes: goalMinutes, now: now);
  }

  ProgressState setLastModule({
    required String id,
    required String title,
    required int goalMinutes,
  }) {
    _prefs.setString(_kModuleId, id);
    _prefs.setString(_kModuleTitle, title);
    return load(goalMinutes: goalMinutes);
  }

  ProgressState setDisplayName(String name, {required int goalMinutes}) {
    _prefs.setString(
        _kName,
        name.trim().isEmpty
            ? ProgressState.defaultDisplayName
            : name.trim());
    return load(goalMinutes: goalMinutes);
  }

  /// XP total actuellement stocké (sans recalcul de journée/semaine) — sert de
  /// clé de fusion à la connexion (« le plus haut XP gagne »).
  int get totalXp => _prefs.getInt(_kXp) ?? 0;

  /// Exporte l'intégralité de la progression vers un snapshot (clés = colonnes
  /// de `public.user_progress`), pour un miroir serveur sans perte.
  Map<String, dynamic> exportSnapshot() => {
        'total_xp': _prefs.getInt(_kXp) ?? 0,
        'streak': _prefs.getInt(_kStreak) ?? 0,
        'streak_freezes': _prefs.getInt(_kFreezes) ?? _initialFreezes,
        'weekly_xp': _prefs.getInt(_kWeeklyXp) ?? 0,
        'week_index': _prefs.getInt(_kWeekIdx),
        'last_week_xp': _prefs.getInt(_kLastWeekXp) ?? 0,
        'seconds_today': _prefs.getInt(_kSeconds) ?? 0,
        'day_key': _prefs.getString(_kDay),
        'quizzes_completed': _prefs.getInt(_kQuizzes) ?? 0,
        'perfect_quizzes': _prefs.getInt(_kPerfect) ?? 0,
        'total_correct': _prefs.getInt(_kCorrect) ?? 0,
        'total_answered': _prefs.getInt(_kAnswered) ?? 0,
        'total_seconds': _prefs.getInt(_kTotalSeconds) ?? 0,
        'last_active_ms': _prefs.getInt(_kLastActive),
        'first_launch_ms': _prefs.getInt(_kFirstLaunch),
        'last_module_id': _prefs.getString(_kModuleId),
        'last_module_title': _prefs.getString(_kModuleTitle),
        'completed_module_ids': _loadCompleted().toList(),
        'history': _loadHistory().map((h) => h.toJson()).toList(),
      };

  /// Réécrit la progression locale depuis un snapshot serveur (restauration à
  /// la connexion / nouvel appareil). Ne touche pas au nom affiché (géré par le
  /// compte). Les clés absentes du snapshot sont laissées inchangées.
  Future<void> importSnapshot(Map<String, dynamic> s) async {
    Future<void> setInt(String key, Object? v) async {
      final n = (v as num?)?.toInt();
      if (n == null) return;
      await _prefs.setInt(key, n);
    }

    Future<void> setStr(String key, Object? v) async {
      if (v is String && v.isNotEmpty) {
        await _prefs.setString(key, v);
      } else {
        await _prefs.remove(key);
      }
    }

    await setInt(_kXp, s['total_xp']);
    await setInt(_kStreak, s['streak']);
    await setInt(_kFreezes, s['streak_freezes']);
    await setInt(_kWeeklyXp, s['weekly_xp']);
    await setInt(_kWeekIdx, s['week_index']);
    await setInt(_kLastWeekXp, s['last_week_xp']);
    await setInt(_kSeconds, s['seconds_today']);
    await setStr(_kDay, s['day_key']);
    await setInt(_kQuizzes, s['quizzes_completed']);
    await setInt(_kPerfect, s['perfect_quizzes']);
    await setInt(_kCorrect, s['total_correct']);
    await setInt(_kAnswered, s['total_answered']);
    await setInt(_kTotalSeconds, s['total_seconds']);
    await setInt(_kLastActive, s['last_active_ms']);
    await setInt(_kFirstLaunch, s['first_launch_ms']);
    await setStr(_kModuleId, s['last_module_id']);
    await setStr(_kModuleTitle, s['last_module_title']);

    final completed = (s['completed_module_ids'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        const [];
    await _prefs.setString(_kCompleted, jsonEncode(completed));

    final history = (s['history'] as List?) ?? const [];
    await _prefs.setString(_kHistory, jsonEncode(history));
  }
}

final progressServiceProvider = Provider<ProgressService>((ref) {
  return ProgressService(ref.watch(sharedPreferencesProvider));
});
