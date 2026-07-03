import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';
import '../data/profile_repository.dart';
import '../domain/onboarding_answers.dart';
import '../domain/orientation_quiz.dart';

/// Gère la saisie de l'onboarding et sa finalisation (persistance locale +
/// synchronisation best-effort vers Supabase).
class OnboardingController extends Notifier<OnboardingAnswers> {
  @override
  OnboardingAnswers build() => const OnboardingAnswers();

  /// (Dé)sélectionne une option. En mono-choix, remplace la sélection.
  void toggleOption(String questionId, String optionId,
      {required bool multiSelect}) {
    final current = {...state.selectionsByQuestion};
    final existing = {...(current[questionId] ?? <String>{})};

    if (multiSelect) {
      existing.contains(optionId)
          ? existing.remove(optionId)
          : existing.add(optionId);
    } else {
      existing
        ..clear()
        ..add(optionId);
    }
    current[questionId] = existing;
    state = state.copyWith(selectionsByQuestion: current);
  }

  void setDailyGoal(int minutes) =>
      state = state.copyWith(dailyGoalMinutes: minutes);

  void setStartingLevel(String levelCode) =>
      state = state.copyWith(startingLevelCode: levelCode);

  /// Parcours recommandé calculé à partir des réponses d'intérêt.
  String get recommendedProfessionSlug =>
      recommendProfession(state.allSelectedOptionIds);

  /// Finalise l'onboarding : enregistre localement (source de vérité pour le
  /// garde de navigation) puis synchronise vers Supabase si une session existe.
  Future<void> finish() async {
    final level = state.startingLevelCode ?? 'debutant';
    final profession = recommendedProfessionSlug;

    await ref.read(onboardingStoreProvider).saveCompletion(
          dailyGoalMinutes: state.dailyGoalMinutes,
          startingLevelCode: level,
          recommendedProfessionSlug: profession,
        );

    await ref.read(profileRepositoryProvider).saveOnboarding(
          dailyGoalMinutes: state.dailyGoalMinutes,
          startingLevelCode: level,
          recommendedProfessionSlug: profession,
        );
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingAnswers>(
        OnboardingController.new);
