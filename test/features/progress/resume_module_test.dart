import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/progress/domain/progress_state.dart';

/// « Continuer mon parcours » : ne reprend un module que s'il n'est pas terminé,
/// sinon renvoie vers le parcours (module suivant). Corrige le cas où le bouton
/// rejouait un module déjà validé (→ écran « Plus de vies »).
void main() {
  ProgressState state({String? lastId, Set<String> completed = const {}}) =>
      ProgressState(
        totalXp: 0,
        streak: 0,
        secondsToday: 0,
        goalMinutes: 5,
        lastModuleId: lastId,
        completedModuleIds: completed,
      );

  test('aucun module ouvert → pas de reprise', () {
    final s = state();
    expect(s.resumeModuleId, isNull);
    expect(s.hasResume, isFalse);
  });

  test('dernier module ouvert non terminé → reprise de ce module', () {
    final s = state(lastId: 'm1');
    expect(s.resumeModuleId, 'm1');
    expect(s.hasResume, isTrue);
  });

  test('dernier module ouvert déjà terminé → pas de reprise (→ parcours)', () {
    final s = state(lastId: 'm1', completed: {'m1'});
    expect(s.resumeModuleId, isNull);
    expect(s.hasResume, isFalse);
  });

  test('module terminé mais un autre en cours resterait repris via lastModuleId', () {
    // Ici lastModuleId pointe sur m2 (en cours) alors que m1 est terminé.
    final s = state(lastId: 'm2', completed: {'m1'});
    expect(s.resumeModuleId, 'm2');
  });
}
