import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/progress/data/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cumul des statistiques via `recordQuiz` (XP, quiz complétés, quiz parfaits,
/// précision, XP hebdo, historique) + persistance (INTAKE 1.7 / 2.2).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final t0 = DateTime(2026, 7, 2, 12, 0, 0);
  const goal = 10;

  Future<ProgressService> boot() async {
    SharedPreferences.setMockInitialValues({});
    return ProgressService(await SharedPreferences.getInstance());
  }

  test('un quiz parfait : XP, compteurs et précision cumulés', () async {
    final svc = await boot();
    final s = svc.recordQuiz(
      xp: 20,
      correct: 5,
      total: 5,
      seconds: 60,
      goalMinutes: goal,
      moduleTitle: 'HTML',
      now: t0,
    );
    expect(s.totalXp, 20);
    expect(s.weeklyXp, 20);
    expect(s.quizzesCompleted, 1);
    expect(s.perfectQuizzes, 1); // correct == total
    expect(s.totalCorrect, 5);
    expect(s.totalAnswered, 5);
    expect(s.history.length, 1);
    expect(s.history.first.title, 'HTML');
  });

  test('deux quiz : cumul XP/quiz, parfait seulement quand 100 %', () async {
    final svc = await boot();
    svc.recordQuiz(
        xp: 20, correct: 5, total: 5, seconds: 60, goalMinutes: goal, now: t0);
    final s = svc.recordQuiz(
        xp: 10, correct: 3, total: 5, seconds: 40, goalMinutes: goal, now: t0);
    expect(s.totalXp, 30);
    expect(s.weeklyXp, 30);
    expect(s.quizzesCompleted, 2);
    expect(s.perfectQuizzes, 1); // le 2e n'est pas parfait
    expect(s.totalCorrect, 8);
    expect(s.totalAnswered, 10);
  });

  test('persistance : nouvelle instance relit l\'XP', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    ProgressService(p).recordQuiz(
        xp: 15, correct: 4, total: 5, seconds: 30, goalMinutes: goal, now: t0);
    // « Redémarrage » : instance neuve, mêmes prefs.
    final s = ProgressService(p).load(goalMinutes: goal, now: t0);
    expect(s.totalXp, 15);
    expect(s.quizzesCompleted, 1);
  });

  test('snapshot : export puis import restaure toute la progression', () async {
    // Progression source : deux quiz, dont un module terminé.
    SharedPreferences.setMockInitialValues({});
    final srcPrefs = await SharedPreferences.getInstance();
    final src = ProgressService(srcPrefs);
    src.recordQuiz(
      xp: 20,
      correct: 5,
      total: 5,
      seconds: 60,
      goalMinutes: goal,
      moduleId: 'm1',
      moduleTitle: 'HTML',
      now: t0,
    );
    final snapshot = src.exportSnapshot();

    // Cible vierge (simule une réinstallation / nouvel appareil).
    SharedPreferences.setMockInitialValues({});
    final dstPrefs = await SharedPreferences.getInstance();
    final dst = ProgressService(dstPrefs);
    await dst.importSnapshot(snapshot);

    final restored = dst.load(goalMinutes: goal, now: t0);
    expect(restored.totalXp, 20);
    expect(restored.quizzesCompleted, 1);
    expect(restored.perfectQuizzes, 1);
    expect(restored.completedModuleIds, {'m1'});
    expect(restored.history.length, 1);
    expect(restored.history.first.title, 'HTML');
    // La série est préservée (dernière activité restaurée, pas de remise à 1).
    expect(restored.streak, 1);
  });

  test('révision : comptée mais pas comme module terminé', () async {
    final svc = await boot();
    final s = svc.recordQuiz(
      xp: 5,
      correct: 3,
      total: 3,
      seconds: 20,
      goalMinutes: goal,
      moduleId: 'm1',
      isReview: true,
      now: t0,
    );
    expect(s.quizzesCompleted, 1);
    expect(s.completedModuleIds, isEmpty); // révision → pas de module terminé
  });
}
