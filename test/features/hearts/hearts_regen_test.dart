import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/hearts/domain/hearts_state.dart';

void main() {
  final t0 = DateTime(2026, 7, 2, 12, 0, 0);

  test('cœurs pleins : aucune ancre, reste au max', () {
    final r = computeRegen(kMaxHearts, null, t0);
    expect(r.hearts, kMaxHearts);
    expect(r.anchor, isNull);
  });

  test('pas encore 2 h écoulées : aucun gain', () {
    final anchor = t0.subtract(const Duration(hours: 1));
    final r = computeRegen(3, anchor, t0);
    expect(r.hearts, 3);
    expect(r.anchor, anchor);
  });

  test('2 h écoulées : +1 cœur, ancre avancée de 2 h', () {
    final anchor = t0.subtract(const Duration(hours: 2, minutes: 5));
    final r = computeRegen(3, anchor, t0);
    expect(r.hearts, 4);
    expect(r.anchor, anchor.add(kHeartRegen));
  });

  test('régénération multiple plafonnée au max, ancre effacée', () {
    final anchor = t0.subtract(const Duration(hours: 10));
    final r = computeRegen(1, anchor, t0);
    expect(r.hearts, kMaxHearts);
    expect(r.anchor, isNull);
  });

  test('depuis zéro : +1 après 2 h', () {
    final anchor = t0.subtract(const Duration(hours: 2));
    final r = computeRegen(0, anchor, t0);
    expect(r.hearts, 1);
  });
}
