import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/spaced_repetition_service.dart';
import '../domain/spaced_repetition.dart';

/// Gère la file de répétition espacée et l'expose à l'UI (accueil, révisions).
class SpacedRepetitionController extends Notifier<SpacedRepetitionState> {
  SpacedRepetitionService get _service =>
      ref.read(spacedRepetitionServiceProvider);

  @override
  SpacedRepetitionState build() =>
      SpacedRepetitionState(_service.load());

  /// À appeler après chaque réponse de quiz.
  void record(String questionId, bool correct) {
    final entries = _service.record(questionId, correct, DateTime.now());
    state = SpacedRepetitionState(entries);
  }

  void refresh() => state = SpacedRepetitionState(_service.load());
}

final spacedRepetitionControllerProvider =
    NotifierProvider<SpacedRepetitionController, SpacedRepetitionState>(
        SpacedRepetitionController.new);

/// Nombre de révisions dues aujourd'hui (pour le nudge d'accueil).
final dueReviewCountProvider = Provider<int>((ref) {
  return ref.watch(spacedRepetitionControllerProvider).dueCount(DateTime.now());
});

/// Ids des questions à réviser maintenant (limité pour une session digeste).
final dueReviewIdsProvider = Provider<List<String>>((ref) {
  final all = ref
      .watch(spacedRepetitionControllerProvider)
      .dueIds(DateTime.now());
  return all.take(15).toList();
});
