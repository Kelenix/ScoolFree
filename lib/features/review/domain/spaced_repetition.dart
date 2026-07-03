// Répétition espacée (courbe d'Ebbinghaus). Logique pure et testable.
//
// Paliers d'intervalle (jours) : 1 → 3 → 7 → 30.
// - Réussite : on avance d'un palier ; réussir le dernier palier = sortie de la
//   file (graduation).
// - Échec : retour au premier palier.

const List<int> kSrIntervalsDays = [1, 3, 7, 30];

/// Entrée de la file de révision pour une question.
class SrEntry {
  const SrEntry({required this.stage, required this.dueMs});

  /// Index de palier (0..3).
  final int stage;

  /// Échéance (ms depuis epoch).
  final int dueMs;

  DateTime get due => DateTime.fromMillisecondsSinceEpoch(dueMs);

  Map<String, dynamic> toJson() => {'s': stage, 'd': dueMs};

  factory SrEntry.fromJson(Map<String, dynamic> json) => SrEntry(
        stage: (json['s'] as num).toInt(),
        dueMs: (json['d'] as num).toInt(),
      );
}

/// Calcule la prochaine entrée après une réponse.
/// Retourne `null` si la question sort définitivement de la file (graduation).
SrEntry? scheduleNext(SrEntry? current, bool correct, DateTime now) {
  int nextStage;
  if (!correct) {
    nextStage = 0; // échec → retour au début
  } else if (current == null) {
    nextStage = 0; // première réussite → entre au palier 0
  } else {
    nextStage = current.stage + 1;
    if (nextStage >= kSrIntervalsDays.length) {
      return null; // dernier palier réussi → graduation
    }
  }
  final due = now.add(Duration(days: kSrIntervalsDays[nextStage]));
  return SrEntry(stage: nextStage, dueMs: due.millisecondsSinceEpoch);
}

/// État de la file de révision (id de question → entrée).
class SpacedRepetitionState {
  const SpacedRepetitionState(this.entries);
  final Map<String, SrEntry> entries;

  List<String> dueIds(DateTime now) {
    final nowMs = now.millisecondsSinceEpoch;
    final due = entries.entries.where((e) => e.value.dueMs <= nowMs).toList()
      ..sort((a, b) => a.value.dueMs.compareTo(b.value.dueMs));
    return due.map((e) => e.key).toList();
  }

  int dueCount(DateTime now) => dueIds(now).length;
}
