import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistance **locale** des choix d'onboarding (objectif, niveau, parcours
/// recommandé) et du flag « onboarding terminé ».
///
/// Source de vérité pour le garde de navigation : fonctionne même sans session
/// Supabase (mode dev). Une synchronisation best-effort vers `public.users` est
/// faite en plus quand une session existe (voir ProfileRepository).
class OnboardingStore {
  OnboardingStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kCompleted = 'onboarding.completed';
  static const _kGoal = 'onboarding.dailyGoalMinutes';
  static const _kLevel = 'onboarding.startingLevelCode';
  static const _kProfession = 'onboarding.recommendedProfessionSlug';

  bool get isCompleted => _prefs.getBool(_kCompleted) ?? false;
  int get dailyGoalMinutes => _prefs.getInt(_kGoal) ?? 10;
  String? get startingLevelCode => _prefs.getString(_kLevel);
  String? get recommendedProfessionSlug => _prefs.getString(_kProfession);

  Future<void> saveCompletion({
    required int dailyGoalMinutes,
    required String startingLevelCode,
    required String recommendedProfessionSlug,
  }) async {
    await _prefs.setInt(_kGoal, dailyGoalMinutes);
    await _prefs.setString(_kLevel, startingLevelCode);
    await _prefs.setString(_kProfession, recommendedProfessionSlug);
    await _prefs.setBool(_kCompleted, true);
  }

  Future<void> setDailyGoal(int minutes) => _prefs.setInt(_kGoal, minutes);

  Future<void> setStartingLevel(String code) =>
      _prefs.setString(_kLevel, code);

  Future<void> reset() async {
    await _prefs.remove(_kCompleted);
    await _prefs.remove(_kGoal);
    await _prefs.remove(_kLevel);
    await _prefs.remove(_kProfession);
  }
}

/// Fourni par un override dans `main()` (après initialisation asynchrone).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider doit être surchargé au démarrage');
});

final onboardingStoreProvider = Provider<OnboardingStore>((ref) {
  return OnboardingStore(ref.watch(sharedPreferencesProvider));
});
