import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../premium/application/premium_controller.dart';
import '../data/hearts_service.dart';
import '../domain/hearts_state.dart';

/// État des cœurs, exposé à l'UI (accueil + quiz). Recharge appliquée à chaque
/// lecture/rafraîchissement. En Premium → vies illimitées.
class HeartsController extends Notifier<HeartsState> {
  HeartsService get _service => ref.read(heartsServiceProvider);

  @override
  HeartsState build() => _service.load(premium: ref.watch(premiumProvider));

  /// Recalcule (applique la régénération temporelle).
  void refresh() => state = _service.load(premium: ref.read(premiumProvider));

  /// Consomme un cœur après une mauvaise réponse (sans effet en Premium).
  void loseHeart() => state = _service.spend(premium: ref.read(premiumProvider));

  /// Recharge complète les vies (après une pub récompensée).
  void refill() => state = _service.refill();
}

final heartsControllerProvider =
    NotifierProvider<HeartsController, HeartsState>(HeartsController.new);
