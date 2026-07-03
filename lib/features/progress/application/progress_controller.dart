import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';
import '../data/progress_service.dart';
import '../domain/progress_state.dart';

/// Expose la progression à l'UI (accueil) et l'alimente depuis les quiz.
class ProgressController extends Notifier<ProgressState> {
  ProgressService get _service => ref.read(progressServiceProvider);
  int get _goal => ref.read(onboardingStoreProvider).dailyGoalMinutes;

  @override
  ProgressState build() => _service.load(goalMinutes: _goal);

  void refresh() => state = _service.load(goalMinutes: _goal);

  void recordQuiz({
    required int xp,
    required int correct,
    required int total,
    required int seconds,
    String? moduleId,
    String? moduleTitle,
    bool isReview = false,
  }) {
    state = _service.recordQuiz(
      xp: xp,
      correct: correct,
      total: total,
      seconds: seconds,
      goalMinutes: _goal,
      moduleId: moduleId,
      moduleTitle: moduleTitle,
      isReview: isReview,
    );
  }

  void setLastModule({required String id, required String title}) {
    state = _service.setLastModule(id: id, title: title, goalMinutes: _goal);
  }

  void setDisplayName(String name) {
    state = _service.setDisplayName(name, goalMinutes: _goal);
  }
}

final progressControllerProvider =
    NotifierProvider<ProgressController, ProgressState>(
        ProgressController.new);
