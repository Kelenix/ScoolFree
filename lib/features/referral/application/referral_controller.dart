import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/local/onboarding_store.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../premium/application/premium_controller.dart';

/// Récompense de parrainage (INTAKE 3.5).
const Duration kReferralReward = Duration(days: 3);

/// Résultat de la tentative de saisie d'un code ami.
enum RedeemResult { success, empty, ownCode, alreadyRedeemed }

/// Caractères du code (sans I/O/0/1 ambigus).
const _codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// Génère un code de parrainage lisible (repli hors-session uniquement).
String generateReferralCode([Random? rng]) {
  final r = rng ?? Random.secure();
  return List.generate(6, (_) => _codeAlphabet[r.nextInt(_codeAlphabet.length)])
      .join();
}

/// Code de parrainage **déterministe et unique par compte**, dérivé de l'id du
/// compte (UUID unique). Stable, jamais partagé entre comptes ni restauré par
/// une sauvegarde. Pur → testable.
String accountReferralCode(String userId) =>
    userId.replaceAll('-', '').substring(0, 8).toUpperCase();

class ReferralInfo {
  const ReferralInfo({
    required this.code,
    required this.redeemed,
    required this.referrals,
  });

  final String code;
  final bool redeemed;

  /// Nombre de personnes parrainées (réel côté serveur ; local = indicatif).
  final int referrals;
}

class ReferralController extends Notifier<ReferralInfo> {
  static const _kCode = 'referral.code';
  static const _kRedeemed = 'referral.redeemed';
  static const _kReferrals = 'referral.count';

  @override
  ReferralInfo build() {
    final prefs = ref.watch(sharedPreferencesProvider);

    // Code lié au COMPTE connecté (unique, stable). Hors session (dev / avant
    // connexion), repli sur un code local — jamais montré à un vrai utilisateur,
    // qui est toujours connecté pour accéder au parrainage.
    String? code;
    if (Env.hasSupabaseConfig) {
      ref.watch(authStateChangesProvider); // recalcul au login/logout
      final userId = ref.watch(currentSessionProvider)?.user.id;
      if (userId != null) code = accountReferralCode(userId);
    }
    if (code == null) {
      code = prefs.getString(_kCode);
      if (code == null || code.isEmpty) {
        code = generateReferralCode();
        prefs.setString(_kCode, code);
      }
    }

    return ReferralInfo(
      code: code,
      redeemed: prefs.getBool(_kRedeemed) ?? false,
      referrals: prefs.getInt(_kReferrals) ?? 0,
    );
  }

  /// Saisie d'un code ami : accorde 3 jours de Premium au filleul.
  /// (La récompense côté parrain et le comptage réel viendront du backend.)
  RedeemResult redeem(String input) {
    final code = input.trim().toUpperCase();
    if (code.isEmpty) return RedeemResult.empty;
    if (code == state.code) return RedeemResult.ownCode;
    if (state.redeemed) return RedeemResult.alreadyRedeemed;

    ref.read(sharedPreferencesProvider).setBool(_kRedeemed, true);
    ref.read(premiumProvider.notifier).grantTrial(kReferralReward);
    state = ReferralInfo(
      code: state.code,
      redeemed: true,
      referrals: state.referrals,
    );
    return RedeemResult.success;
  }
}

final referralControllerProvider =
    NotifierProvider<ReferralController, ReferralInfo>(ReferralController.new);
