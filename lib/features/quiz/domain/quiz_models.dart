// Modèles du moteur de quiz (les solutions n'y figurent jamais tant que la
// réponse n'est pas validée côté serveur).

const _choiceFormats = {
  'qcm',
  'vrai_faux',
  'fill_blank',
  'spot_output',
  'bug_hunting',
};

class QuizOption {
  const QuizOption({required this.key, required this.content});
  final String key;
  final String content;

  factory QuizOption.fromJson(Map<String, dynamic> json) => QuizOption(
        key: json['key'] as String,
        content: (json['content'] as String?) ?? '',
      );
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.format,
    required this.difficulty,
    required this.questionText,
    this.codeSnippet,
    this.options = const [],
    this.lefts = const [],
    this.rights = const [],
  });

  final String id;
  final String format;
  final String difficulty;
  final String questionText;
  final String? codeSnippet;

  /// Choix (formats à choix) ou lignes de code (drag_drop).
  final List<QuizOption> options;

  /// match_pairs : termes de gauche / valeurs de droite (déjà mélangés serveur).
  final List<String> lefts;
  final List<String> rights;

  bool get isChoice => _choiceFormats.contains(format);
  bool get isDrag => format == 'drag_drop';
  bool get isPairs => format == 'match_pairs';

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'] as String,
        format: json['format'] as String,
        difficulty: (json['difficulty'] as String?) ?? 'facile',
        questionText: (json['question_text'] as String?) ?? '',
        codeSnippet: json['code_snippet'] as String?,
        options: ((json['options'] as List?) ?? const [])
            .map((e) => QuizOption.fromJson(e as Map<String, dynamic>))
            .toList(),
        lefts: ((json['lefts'] as List?) ?? const [])
            .map((e) => e as String)
            .toList(),
        rights: ((json['rights'] as List?) ?? const [])
            .map((e) => e as String)
            .toList(),
      );
}

/// Résultat de validation renvoyé par la RPC `check_answer`.
class AnswerResult {
  const AnswerResult({
    required this.correct,
    this.correctChoiceKeys = const [],
    this.explanation,
    this.memoryTip,
    this.wrongExplanation,
  });

  final bool correct;

  /// Pour les formats à choix : clés correctes (mise en évidence).
  final List<String> correctChoiceKeys;
  final String? explanation;
  final String? memoryTip;
  final String? wrongExplanation;

  factory AnswerResult.fromJson(Map<String, dynamic> json) {
    final ca = json['correct_answer'];
    final keys = <String>[];
    if (ca is List) {
      for (final e in ca) {
        if (e is String) keys.add(e);
      }
    }
    return AnswerResult(
      correct: json['correct'] == true,
      correctChoiceKeys: keys,
      explanation: json['explanation'] as String?,
      memoryTip: json['memory_tip'] as String?,
      wrongExplanation: json['wrong_explanation'] as String?,
    );
  }
}
