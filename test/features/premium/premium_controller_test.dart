import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/core/local/onboarding_store.dart';
import 'package:scoolfree/features/premium/application/premium_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gating Premium (INTAKE 3.1) : flag permanent + essai temporaire (parrainage).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  Future<void> boot(Map<String, Object> initial) async {
    SharedPreferences.setMockInitialValues(initial);
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
  }

  test('par défaut : non Premium', () async {
    await boot({});
    expect(container.read(premiumProvider), isFalse);
  });

  test('setActive(true) → Premium ; setActive(false) → non Premium', () async {
    await boot({});
    final ctrl = container.read(premiumProvider.notifier);
    ctrl.setActive(true);
    expect(container.read(premiumProvider), isTrue);
    ctrl.setActive(false);
    expect(container.read(premiumProvider), isFalse);
  });

  test('grantTrial(3 jours) → Premium temporaire actif', () async {
    await boot({});
    container.read(premiumProvider.notifier).grantTrial(const Duration(days: 3));
    expect(container.read(premiumProvider), isTrue);
  });

  test('essai déjà expiré → non Premium', () async {
    final past = DateTime.now()
        .subtract(const Duration(days: 1))
        .millisecondsSinceEpoch;
    await boot({'premium.untilMs': past});
    expect(container.read(premiumProvider), isFalse);
  });

  test('grantTrial cumulable : 2 × 3 jours restent actifs', () async {
    await boot({});
    final ctrl = container.read(premiumProvider.notifier);
    ctrl.grantTrial(const Duration(days: 3));
    ctrl.grantTrial(const Duration(days: 3));
    expect(container.read(premiumProvider), isTrue);
  });

  test('abonnement permanent prime sur l\'absence d\'essai', () async {
    await boot({'premium.active': true});
    expect(container.read(premiumProvider), isTrue);
  });
}
