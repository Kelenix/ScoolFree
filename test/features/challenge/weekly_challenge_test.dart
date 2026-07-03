import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/challenge/domain/weekly_challenge.dart';

void main() {
  test('index de semaine stable dans la même semaine', () {
    final a = currentWeekIndex(DateTime.utc(2026, 7, 2)); // jeudi
    final b = currentWeekIndex(DateTime.utc(2026, 7, 5)); // dimanche même semaine
    expect(a, b);
  });

  test('index de semaine change d\'une semaine à l\'autre', () {
    final a = currentWeekIndex(DateTime.utc(2026, 7, 2));
    final b = currentWeekIndex(DateTime.utc(2026, 7, 12)); // +10 jours
    expect(a, isNot(b));
  });

  test('weekKeyFor produit une clé lisible', () {
    expect(weekKeyFor(2947), 'W2947');
  });
}
