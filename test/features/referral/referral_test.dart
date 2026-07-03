import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/core/local/onboarding_store.dart';
import 'package:scoolfree/features/premium/application/premium_controller.dart';
import 'package:scoolfree/features/referral/application/referral_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generateReferralCode : 6 caractères de l\'alphabet autorisé', () {
    final code = generateReferralCode();
    expect(code.length, 6);
    expect(RegExp(r'^[A-HJ-NP-Z2-9]{6}$').hasMatch(code), isTrue);
  });

  group('redeem', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
    });

    test('code vide → empty', () {
      final r = container.read(referralControllerProvider.notifier).redeem('');
      expect(r, RedeemResult.empty);
    });

    test('son propre code → ownCode', () {
      final own = container.read(referralControllerProvider).code;
      final r = container.read(referralControllerProvider.notifier).redeem(own);
      expect(r, RedeemResult.ownCode);
    });

    test('code ami valide → success + Premium (essai) accordé', () {
      expect(container.read(premiumProvider), isFalse);
      final r =
          container.read(referralControllerProvider.notifier).redeem('AB23CD');
      expect(r, RedeemResult.success);
      expect(container.read(referralControllerProvider).redeemed, isTrue);
      expect(container.read(premiumProvider), isTrue);
    });

    test('deuxième code → alreadyRedeemed', () {
      final ctrl = container.read(referralControllerProvider.notifier);
      ctrl.redeem('AB23CD');
      expect(ctrl.redeem('EF45GH'), RedeemResult.alreadyRedeemed);
    });
  });
}
