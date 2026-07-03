import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Gestion des publicités AdMob (INTAKE 3.6) : interstitiel **entre** les quiz et
/// pub **récompensée** (récupération de vies). Jamais pendant un quiz/leçon,
/// jamais de bannière. Aucune pub en Premium (géré par l'appelant).
///
/// ⚠️ IDs de **TEST** Google (fonctionnels sans compte). À remplacer par tes ID
/// AdMob réels avant publication (voir docs/manual-tasks.md), y compris l'App ID
/// dans AndroidManifest.xml / Info.plist.
class AdService {
  static const _androidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const _iosInterstitial = 'ca-app-pub-3940256099942544/4411468910';
  static const _androidRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const _iosRewarded = 'ca-app-pub-3940256099942544/1712485313';

  bool _initialized = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  String get _interstitialUnit =>
      Platform.isIOS ? _iosInterstitial : _androidInterstitial;
  String get _rewardedUnit => Platform.isIOS ? _iosRewarded : _androidRewarded;

  Future<void> initialize() async {
    if (_initialized || !_supported) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _preloadInterstitial();
      _preloadRewarded();
    } catch (e) {
      debugPrint('AdService: init impossible ($e).');
    }
  }

  // --- Interstitiel (entre les quiz) -----------------------------------------
  void _preloadInterstitial() {
    if (!_supported) return;
    InterstitialAd.load(
      adUnitId: _interstitialUnit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  Future<void> showInterstitial() async {
    await initialize();
    final ad = _interstitial;
    if (ad == null) return; // pas prête → on n'insiste pas
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _preloadInterstitial();
      },
    );
    await ad.show();
  }

  // --- Pub récompensée (récupérer des vies) ----------------------------------
  void _preloadRewarded() {
    if (!_supported) return;
    RewardedAd.load(
      adUnitId: _rewardedUnit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  /// Affiche une pub récompensée. Retourne `true` si la récompense est gagnée.
  Future<bool> showRewarded() async {
    await initialize();
    if (_rewarded == null) await _loadRewardedAndWait();
    final ad = _rewarded;
    if (ad == null) return false;
    _rewarded = null;

    final completer = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadRewarded();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _preloadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (ad, reward) => earned = true);
    return completer.future;
  }

  Future<void> _loadRewardedAndWait() async {
    if (!_supported) return;
    final completer = Completer<void>();
    RewardedAd.load(
      adUnitId: _rewardedUnit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          if (!completer.isCompleted) completer.complete();
        },
        onAdFailedToLoad: (_) {
          _rewarded = null;
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );
    await completer.future.timeout(const Duration(seconds: 8),
        onTimeout: () {});
  }
}

final adServiceProvider = Provider<AdService>((ref) => AdService());
