import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/review/domain/spaced_repetition.dart';

void main() {
  final now = DateTime(2026, 7, 2, 12);

  test('première réussite → palier 0, dû dans 1 jour', () {
    final e = scheduleNext(null, true, now)!;
    expect(e.stage, 0);
    expect(e.due, DateTime(2026, 7, 3, 12));
  });

  test('réussites successives montent les paliers 1→3→7→30', () {
    var e = scheduleNext(null, true, now)!; // stage 0, +1j
    e = scheduleNext(e, true, now)!; // stage 1, +3j
    expect(e.stage, 1);
    expect(e.due, DateTime(2026, 7, 5, 12));
    e = scheduleNext(e, true, now)!; // stage 2, +7j
    expect(e.stage, 2);
    e = scheduleNext(e, true, now)!; // stage 3, +30j
    expect(e.stage, 3);
    // Réussir le dernier palier → graduation (sortie de la file).
    expect(scheduleNext(e, true, now), isNull);
  });

  test('échec → retour au palier 0', () {
    final e2 = scheduleNext(const SrEntry(stage: 2, dueMs: 0), false, now)!;
    expect(e2.stage, 0);
    expect(e2.due, DateTime(2026, 7, 3, 12));
  });

  test('dueIds ne renvoie que les entrées échues', () {
    final state = SpacedRepetitionState({
      'due': SrEntry(stage: 0, dueMs: now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch),
      'future': SrEntry(stage: 0, dueMs: now.add(const Duration(days: 2)).millisecondsSinceEpoch),
    });
    expect(state.dueIds(now), ['due']);
    expect(state.dueCount(now), 1);
  });
}
