import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/local/onboarding_store.dart';
import '../domain/spaced_repetition.dart';

/// Persistance locale de la file de répétition espacée (id question → entrée),
/// sérialisée en JSON dans les préférences.
class SpacedRepetitionService {
  SpacedRepetitionService(this._prefs);
  final SharedPreferences _prefs;

  static const _key = 'sr.entries';

  Map<String, SrEntry> load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (k, v) => MapEntry(k, SrEntry.fromJson(v as Map<String, dynamic>)),
    );
  }

  Future<void> _save(Map<String, SrEntry> entries) async {
    final encoded =
        jsonEncode(entries.map((k, v) => MapEntry(k, v.toJson())));
    await _prefs.setString(_key, encoded);
  }

  /// Applique le résultat d'une réponse et renvoie la file à jour.
  Map<String, SrEntry> record(String questionId, bool correct, DateTime now) {
    final entries = load();
    final next = scheduleNext(entries[questionId], correct, now);
    if (next == null) {
      entries.remove(questionId); // graduation
    } else {
      entries[questionId] = next;
    }
    _save(entries);
    return entries;
  }
}

final spacedRepetitionServiceProvider =
    Provider<SpacedRepetitionService>((ref) {
  return SpacedRepetitionService(ref.watch(sharedPreferencesProvider));
});
