import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/config/env.dart';

/// Intégration RevenueCat (abonnements Premium, INTAKE 3.2/3.3/3.4).
///
/// Défensive : si aucune clé RevenueCat n'est fournie (`--dart-define`), le
/// service est inerte et l'app utilise l'abonnement **simulé** (dev). L'`entitlement`
/// attendu côté RevenueCat s'appelle `premium`.
class PurchaseService {
  static const _entitlement = 'premium';

  bool get isConfigured => Env.hasRevenueCat;

  /// Initialise RevenueCat et notifie l'état Premium (abonnement actif ?).
  Future<void> init({required void Function(bool active) onPremiumChanged}) async {
    if (!isConfigured) return;
    try {
      await Purchases.configure(PurchasesConfiguration(Env.revenueCatApiKey));
      Purchases.addCustomerInfoUpdateListener(
        (info) => onPremiumChanged(_active(info)),
      );
      final info = await Purchases.getCustomerInfo();
      onPremiumChanged(_active(info));
    } catch (e) {
      debugPrint('RevenueCat: init impossible ($e).');
    }
  }

  /// Offres d'abonnement disponibles (vide si non configuré/erreur).
  Future<List<Package>> offerings() async {
    if (!isConfigured) return const [];
    try {
      final offerings = await Purchases.getOfferings();
      return offerings.current?.availablePackages ?? const [];
    } catch (e) {
      debugPrint('RevenueCat: offres indisponibles ($e).');
      return const [];
    }
  }

  /// Achète un abonnement ; retourne `true` si Premium devient actif.
  Future<bool> purchase(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return _active(result.customerInfo);
    } catch (e) {
      debugPrint('RevenueCat: achat annulé/échoué ($e).');
      return false;
    }
  }

  /// Restaure les achats existants.
  Future<bool> restore() async {
    if (!isConfigured) return false;
    try {
      return _active(await Purchases.restorePurchases());
    } catch (e) {
      debugPrint('RevenueCat: restauration impossible ($e).');
      return false;
    }
  }

  bool _active(CustomerInfo info) =>
      info.entitlements.active.containsKey(_entitlement);
}

final purchaseServiceProvider = Provider<PurchaseService>((ref) {
  return PurchaseService();
});
