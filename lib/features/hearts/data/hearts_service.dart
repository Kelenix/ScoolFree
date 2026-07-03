import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/local/onboarding_store.dart';
import '../domain/hearts_state.dart';

/// Persistance locale des cœurs et application de la logique de recharge.
///
/// Source de vérité locale (fonctionne sans session en dev). Anti-abus serveur
/// autoritatif prévu en durcissement ultérieur (Phase 3).
class HeartsService {
  HeartsService(this._prefs);

  final SharedPreferences _prefs;

  static const _kCount = 'hearts.count';
  static const _kAnchor = 'hearts.anchorMs';

  /// Recalcule l'état courant (applique la régénération) et le persiste.
  HeartsState load({required bool premium, DateTime? now}) {
    if (premium) {
      return const HeartsState(hearts: kMaxHearts, unlimited: true);
    }
    now ??= DateTime.now();
    final stored = _prefs.getInt(_kCount) ?? kMaxHearts;
    final anchorMs = _prefs.getInt(_kAnchor);
    final anchor =
        anchorMs == null ? null : DateTime.fromMillisecondsSinceEpoch(anchorMs);

    final res = computeRegen(stored, anchor, now);
    _persist(res);
    return HeartsState(
      hearts: res.hearts,
      unlimited: false,
      nextRefillAt: res.anchor?.add(kHeartRegen),
    );
  }

  /// Consomme un cœur (mauvaise réponse). Sans effet en Premium ou si déjà à 0.
  HeartsState spend({required bool premium, DateTime? now}) {
    if (premium) {
      return const HeartsState(hearts: kMaxHearts, unlimited: true);
    }
    now ??= DateTime.now();
    final state = load(premium: false, now: now);
    if (state.hearts <= 0) return state;

    final wasFull = state.hearts >= kMaxHearts;
    final newHearts = state.hearts - 1;
    // Démarrer/POURSUIVRE le compte à rebours : si on était plein, l'ancre part
    // de maintenant ; sinon on conserve l'ancre en cours (déjà persistée).
    final anchor = wasFull
        ? now
        : (_prefs.getInt(_kAnchor) != null
            ? DateTime.fromMillisecondsSinceEpoch(_prefs.getInt(_kAnchor)!)
            : now);
    _persist(RegenResult(newHearts, newHearts >= kMaxHearts ? null : anchor));
    return HeartsState(
      hearts: newHearts,
      unlimited: false,
      nextRefillAt: newHearts >= kMaxHearts ? null : anchor.add(kHeartRegen),
    );
  }

  /// Recharge complète les vies (récompense de pub, INTAKE 3.6).
  HeartsState refill() {
    _persist(RegenResult(kMaxHearts, null));
    return const HeartsState(hearts: kMaxHearts, unlimited: false);
  }

  void _persist(RegenResult res) {
    _prefs.setInt(_kCount, res.hearts);
    if (res.anchor == null) {
      _prefs.remove(_kAnchor);
    } else {
      _prefs.setInt(_kAnchor, res.anchor!.millisecondsSinceEpoch);
    }
  }
}

final heartsServiceProvider = Provider<HeartsService>((ref) {
  return HeartsService(ref.watch(sharedPreferencesProvider));
});
