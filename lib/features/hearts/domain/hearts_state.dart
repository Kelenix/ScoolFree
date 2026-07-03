// État des vies (cœurs) et logique pure de recharge (testable sans stockage).

const int kMaxHearts = 5;
const Duration kHeartRegen = Duration(hours: 2);

class HeartsState {
  const HeartsState({
    required this.hearts,
    required this.unlimited,
    this.nextRefillAt,
  });

  final int hearts;

  /// Vrai en Premium : vies illimitées (jamais décrémentées).
  final bool unlimited;

  /// Instant du prochain gain d'un cœur (null si pleines ou illimitées).
  final DateTime? nextRefillAt;

  bool get isEmpty => !unlimited && hearts <= 0;
  bool get isFull => unlimited || hearts >= kMaxHearts;
}

/// Résultat pur du calcul de recharge : nombre de cœurs + nouvelle ancre de
/// régénération (null quand les cœurs sont pleins).
class RegenResult {
  const RegenResult(this.hearts, this.anchor);
  final int hearts;
  final DateTime? anchor;
}

/// Recalcule les cœurs à partir du nombre stocké et de l'ancre de régénération.
///
/// Modèle « à la Duolingo » : un cœur regagné toutes les [regen]. L'ancre marque
/// le début du compte à rebours du prochain cœur.
RegenResult computeRegen(
  int storedHearts,
  DateTime? anchor,
  DateTime now, {
  int max = kMaxHearts,
  Duration regen = kHeartRegen,
}) {
  if (storedHearts >= max) return RegenResult(max, null);
  final a = anchor ?? now;
  final gained = now.difference(a).inSeconds ~/ regen.inSeconds;
  if (gained <= 0) return RegenResult(storedHearts.clamp(0, max), a);
  final total = storedHearts + gained;
  if (total >= max) return RegenResult(max, null);
  return RegenResult(total, a.add(regen * gained));
}
