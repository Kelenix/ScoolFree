import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/badges/domain/badge.dart';
import 'package:scoolfree/features/progress/domain/progress_state.dart';

void main() {
  test('aucun badge sur une progression vierge', () {
    const p = ProgressState(
        totalXp: 0, streak: 0, secondsToday: 0, goalMinutes: 10);
    expect(evaluateBadges(p), isEmpty);
  });

  test('premiers pas + perfectionniste débloqués', () {
    const p = ProgressState(
      totalXp: 30,
      streak: 1,
      secondsToday: 0,
      goalMinutes: 10,
      quizzesCompleted: 1,
      perfectQuizzes: 1,
    );
    final ids = evaluateBadges(p);
    expect(ids, contains('premiers-pas'));
    expect(ids, contains('perfectionniste'));
    expect(ids, isNot(contains('machine-de-guerre')));
  });

  test('machine de guerre à 30 jours de série', () {
    const p = ProgressState(
        totalXp: 0, streak: 30, secondsToday: 0, goalMinutes: 10);
    expect(evaluateBadges(p), contains('machine-de-guerre'));
    expect(evaluateBadges(p), contains('sur-la-lancee'));
  });
}
