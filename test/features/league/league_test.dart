import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/league/domain/league.dart';

void main() {
  test('classement déterministe pour une même semaine/ligue', () {
    final a = weeklyStandings(weekSeed: 42, tierIndex: 0, userXp: 100);
    final b = weeklyStandings(weekSeed: 42, tierIndex: 0, userXp: 100);
    expect(a.map((c) => '${c.name}:${c.xp}').toList(),
        b.map((c) => '${c.name}:${c.xp}').toList());
  });

  test('l\'utilisateur figure dans le classement, trié par XP décroissant', () {
    final s = weeklyStandings(weekSeed: 1, tierIndex: 0, userXp: 999999);
    expect(s.length, kLeagueSize);
    expect(s.any((c) => c.isUser), isTrue);
    // XP décroissant.
    for (var i = 1; i < s.length; i++) {
      expect(s[i - 1].xp >= s[i].xp, isTrue);
    }
    // Un très gros XP → 1re place → zone de promotion.
    expect(s.indexWhere((c) => c.isUser), 0);
  });

  test('tierDelta : promotion / relégation / maintien', () {
    expect(tierDelta(0, 30), 1); // top 3
    expect(tierDelta(2, 30), 1);
    expect(tierDelta(3, 30), 0); // milieu
    expect(tierDelta(27, 30), -1); // 3 derniers
    expect(tierDelta(29, 30), -1);
  });

  test('applyTierDelta borné aux paliers existants', () {
    expect(applyTierDelta(0, -1), 0); // pas en dessous de Bronze
    expect(applyTierDelta(kLeagues.length - 1, 1), kLeagues.length - 1); // pas au-dessus de Maître
  });
}
