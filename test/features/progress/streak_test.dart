import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/progress/domain/progress_state.dart';

void main() {
  final now = DateTime(2026, 7, 2, 20, 0);

  test('premier jour : streak = 1', () {
    final r = updateStreak(currentStreak: 0, lastActive: null, now: now);
    expect(r.streak, 1);
  });

  test('même jour : streak inchangé', () {
    final r = updateStreak(
        currentStreak: 4, lastActive: DateTime(2026, 7, 2, 8), now: now);
    expect(r.streak, 4);
  });

  test('activité la veille : +1', () {
    final r = updateStreak(
        currentStreak: 4, lastActive: DateTime(2026, 7, 1, 9), now: now);
    expect(r.streak, 5);
  });

  test('trou de plusieurs jours : remise à 1', () {
    final r = updateStreak(
        currentStreak: 9, lastActive: DateTime(2026, 6, 28), now: now);
    expect(r.streak, 1);
    expect(r.freezesConsumed, 0);
  });

  test('un jour manqué + protection dispo : série sauvée, -1 protection', () {
    final r = updateStreak(
      currentStreak: 9,
      lastActive: DateTime(2026, 6, 30), // avant-hier (1 jour manqué)
      now: now,
      freezes: 2,
    );
    expect(r.streak, 10);
    expect(r.freezesConsumed, 1);
  });

  test('un jour manqué mais aucune protection : remise à 1', () {
    final r = updateStreak(
      currentStreak: 9,
      lastActive: DateTime(2026, 6, 30),
      now: now,
      freezes: 0,
    );
    expect(r.streak, 1);
    expect(r.freezesConsumed, 0);
  });

  test('deux jours manqués : protection insuffisante, remise à 1', () {
    final r = updateStreak(
      currentStreak: 9,
      lastActive: DateTime(2026, 6, 29), // 2 jours manqués
      now: now,
      freezes: 5,
    );
    expect(r.streak, 1);
    expect(r.freezesConsumed, 0);
  });

  test('dailyProgress plafonné à 1', () {
    const s = ProgressState(
        totalXp: 0, streak: 0, secondsToday: 3600, goalMinutes: 10);
    expect(s.minutesToday, 60);
    expect(s.dailyProgress, 1.0);
  });
}
