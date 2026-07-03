import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';
import '../../content/application/content_providers.dart';
import '../../quiz/data/quiz_repository.dart';
import '../../quiz/domain/quiz_models.dart';
import '../domain/weekly_challenge.dart';

/// Suit les semaines dont le défi a été relevé (persistance locale).
class ChallengeController extends Notifier<Set<String>> {
  static const _key = 'challenge.completedWeeks';

  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    return (jsonDecode(raw) as List).map((e) => e as String).toSet();
  }

  bool isWeekCompleted(String weekKey) => state.contains(weekKey);

  void markCompleted(String weekKey) {
    if (state.contains(weekKey)) return;
    final next = {...state, weekKey};
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(next.toList()));
    state = next;
  }
}

final challengeControllerProvider =
    NotifierProvider<ChallengeController, Set<String>>(ChallengeController.new);

/// Clé de la semaine courante (ex. 'W2947').
final currentWeekKeyProvider = Provider<String>((ref) {
  return weekKeyFor(currentWeekIndex(DateTime.now()));
});

/// Le défi est-il déjà relevé cette semaine ?
final challengeDoneThisWeekProvider = Provider<bool>((ref) {
  final week = ref.watch(currentWeekKeyProvider);
  return ref.watch(challengeControllerProvider).contains(week);
});

/// Questions du défi de la semaine (déterministes par semaine + métier).
final challengeQuestionsProvider =
    FutureProvider.autoDispose<List<QuizQuestion>>((ref) async {
  final slug = ref.watch(activeProfessionProvider);
  final seed = currentWeekIndex(DateTime.now());
  return ref.watch(quizRepositoryProvider).getChallengeQuestions(
        slug,
        seed: seed,
        count: kChallengeQuestionCount,
      );
});
