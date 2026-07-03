import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/local/onboarding_store.dart';
import '../../progress/application/progress_controller.dart';
import '../domain/badge.dart';

/// Suit les badges débloqués. Réévalue automatiquement à chaque changement de
/// progression et persiste les nouveaux badges obtenus.
class BadgeController extends Notifier<Set<String>> {
  static const _key = 'badges.unlocked';

  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = _load(prefs);
    // Réévalue selon la progression courante (réactif).
    final progress = ref.watch(progressControllerProvider);
    final met = evaluateBadges(progress);
    final all = {...stored, ...met};
    if (all.length != stored.length) {
      prefs.setString(_key, jsonEncode(all.toList()));
    }
    return all;
  }

  Set<String> _load(SharedPreferences prefs) {
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    return (jsonDecode(raw) as List).map((e) => e as String).toSet();
  }
}

final badgeControllerProvider =
    NotifierProvider<BadgeController, Set<String>>(BadgeController.new);
