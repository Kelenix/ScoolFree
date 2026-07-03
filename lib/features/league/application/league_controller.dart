import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';
import '../../challenge/domain/weekly_challenge.dart';
import '../../progress/application/progress_controller.dart';
import '../domain/league.dart';

/// Ligue courante (index de palier), avec traitement des montées/descentes au
/// changement de semaine, calculé sur l'XP de la semaine écoulée.
class LeagueController extends Notifier<int> {
  static const _kTier = 'league.tier';
  static const _kLastWeek = 'league.lastProcessedWeek';

  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final progress = ref.watch(progressControllerProvider);
    final currentWeek = currentWeekIndex(DateTime.now());

    var tier = prefs.getInt(_kTier) ?? 0;
    final lastWeek = prefs.getInt(_kLastWeek);

    if (lastWeek != null && lastWeek < currentWeek) {
      // La semaine `lastWeek` vient de se terminer : on classe l'utilisateur
      // avec son XP de la semaine écoulée puis on applique montée/descente.
      final standings = weeklyStandings(
        weekSeed: lastWeek,
        tierIndex: tier,
        userXp: progress.lastWeekXp,
      );
      final rank = standings.indexWhere((c) => c.isUser);
      tier = applyTierDelta(tier, tierDelta(rank, standings.length));
      prefs.setInt(_kTier, tier);
    }
    prefs.setInt(_kLastWeek, currentWeek);
    return tier;
  }
}

final leagueControllerProvider =
    NotifierProvider<LeagueController, int>(LeagueController.new);

/// Classement de la ligue courante cette semaine (pour l'écran).
final leagueStandingsProvider = Provider<List<Competitor>>((ref) {
  final tier = ref.watch(leagueControllerProvider);
  final progress = ref.watch(progressControllerProvider);
  return weeklyStandings(
    weekSeed: currentWeekIndex(DateTime.now()),
    tierIndex: tier,
    userXp: progress.weeklyXp,
  );
});
