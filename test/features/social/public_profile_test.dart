import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/badges/domain/badge.dart';
import 'package:scoolfree/features/progress/domain/rank.dart';
import 'package:scoolfree/features/social/domain/public_profile.dart';

/// Profil public (Inc-24) : mapping de la RPC `get_public_profile`, respect du
/// gating (sections masquées = valeurs nulles) et dérivation rang/badges.
void main() {
  test('fromRpc : profil complet mappé correctement', () {
    final p = PublicProfile.fromRpc({
      'display_name': 'Ada',
      'public_code': 'AB12CD34',
      'member_since': '2026-01-15T10:00:00Z',
      'show_parcours': true,
      'show_badges': true,
      'show_rank': true,
      'show_stats': true,
      'total_xp': 600,
      'streak': 8,
      'quizzes_completed': 12,
      'perfect_quizzes': 3,
      'total_correct': 45,
      'total_answered': 60,
      'total_seconds': 1800,
      'completed_count': 6,
      'profession_name': 'Développeur Backend',
    });

    expect(p.displayName, 'Ada');
    expect(p.code, 'AB12CD34');
    expect(p.memberSince, isNotNull);
    expect(p.hasAnySection, isTrue);
    expect(p.averageScore, closeTo(45 / 60, 1e-9));
    expect(p.totalMinutes, 30);
    expect(p.professionName, 'Développeur Backend');
  });

  test('fromRpc : sections masquées → valeurs nulles, flags à false', () {
    final p = PublicProfile.fromRpc({
      'display_name': 'Grace',
      'public_code': 'ZZ99YY88',
      'show_parcours': false,
      'show_badges': false,
      'show_rank': true,
      'show_stats': false,
      'total_xp': 350,
      // stats/parcours non renvoyées par le serveur car masquées
    });

    expect(p.showRank, isTrue);
    expect(p.showStats, isFalse);
    expect(p.showBadges, isFalse);
    expect(p.totalXp, 350);
    expect(p.streak, isNull);
    expect(p.completedCount, isNull);
    expect(p.averageScore, 0); // pas de réponses exposées
  });

  test('asProgressState : rang et badges dérivés des stats publiques', () {
    final p = PublicProfile.fromRpc({
      'display_name': 'Linus',
      'public_code': 'CODE0001',
      'show_badges': true,
      'show_rank': true,
      'total_xp': 600, // ≥ 500 → badge « Érudit », rang Platine (≥ 300, < 700 → Or)
      'streak': 8, // ≥ 7 → badge « Sur la lancée »
      'quizzes_completed': 12, // ≥ 10 → « Marathonien » (+ « Premiers pas »)
      'perfect_quizzes': 1, // ≥ 1 → « Perfectionniste »
      'total_answered': 100, // ≥ 100 → « Cerveau d'acier »
      'completed_count': 6, // ≥ 5 → « Explorateur »
    });

    final derived = p.asProgressState();
    expect(derived.completedModuleCount, 6);

    final rank = rankForXp(p.totalXp ?? 0);
    expect(rank.current.name, 'Or'); // 300 ≤ 600 < 700

    final badges = evaluateBadges(derived);
    expect(badges, contains('erudit'));
    expect(badges, contains('sur-la-lancee'));
    expect(badges, contains('marathonien'));
    expect(badges, contains('explorateur'));
    expect(badges, contains('cerveau-dacier'));
  });

  test('fromRpc : nom vide → repli sur le nom par défaut', () {
    final p = PublicProfile.fromRpc({'display_name': '', 'public_code': 'X'});
    expect(p.displayName, isNotEmpty);
    expect(p.hasAnySection, isFalse);
  });
}
