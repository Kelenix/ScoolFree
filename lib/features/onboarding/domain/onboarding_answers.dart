/// État immuable des réponses d'onboarding en cours de saisie.
class OnboardingAnswers {
  const OnboardingAnswers({
    this.selectionsByQuestion = const {},
    this.dailyGoalMinutes = 10,
    this.startingLevelCode,
  });

  /// questionId → identifiants d'options sélectionnées (un seul si mono-choix).
  final Map<String, Set<String>> selectionsByQuestion;
  final int dailyGoalMinutes;

  /// 'debutant' (vrai débutant) ou 'intermediaire' (faux débutant).
  final String? startingLevelCode;

  Set<String> get allSelectedOptionIds =>
      selectionsByQuestion.values.expand((s) => s).toSet();

  bool hasAnswered(String questionId) =>
      (selectionsByQuestion[questionId] ?? const {}).isNotEmpty;

  OnboardingAnswers copyWith({
    Map<String, Set<String>>? selectionsByQuestion,
    int? dailyGoalMinutes,
    String? startingLevelCode,
  }) {
    return OnboardingAnswers(
      selectionsByQuestion: selectionsByQuestion ?? this.selectionsByQuestion,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      startingLevelCode: startingLevelCode ?? this.startingLevelCode,
    );
  }
}
