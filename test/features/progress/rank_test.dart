import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/progress/domain/rank.dart';

void main() {
  test('0 XP → Bronze, progression vers Argent', () {
    final r = rankForXp(0);
    expect(r.current.name, 'Bronze');
    expect(r.next?.name, 'Argent');
    expect(r.progress, 0);
    expect(r.xpToNext, 100);
  });

  test('à mi-chemin entre deux rangs', () {
    final r = rankForXp(200); // Argent (100..300)
    expect(r.current.name, 'Argent');
    expect(r.progress, closeTo(0.5, 0.001));
    expect(r.xpToNext, 100);
  });

  test('XP élevé → Maître, rang maximal', () {
    final r = rankForXp(5000);
    expect(r.current.name, 'Maître');
    expect(r.isMax, isTrue);
    expect(r.progress, 1);
  });
}
