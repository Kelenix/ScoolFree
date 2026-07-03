// Pack hors-ligne d'un métier : contenu complet (parcours, leçons, questions
// AVEC solutions) + correction locale. Logique pure et testable.

import 'dart:math';

import '../../content/domain/content_models.dart';
import '../../quiz/domain/quiz_models.dart';

/// Question de pack : énoncé + options + solutions + explications.
class PackQuestion {
  const PackQuestion({
    required this.id,
    required this.format,
    required this.difficulty,
    this.codeSnippet,
    required this.questionText,
    this.explanation,
    this.memoryTip,
    this.options = const [],
    this.pairs = const [],
  });

  final String id;
  final String format;
  final String difficulty;
  final String? codeSnippet;
  final String questionText;
  final String? explanation;
  final String? memoryTip;
  final List<PackOption> options;
  final List<PackPair> pairs;

  factory PackQuestion.fromJson(Map<String, dynamic> j) => PackQuestion(
        id: j['id'] as String,
        format: j['format'] as String,
        difficulty: (j['difficulty'] as String?) ?? 'facile',
        codeSnippet: j['code_snippet'] as String?,
        questionText: (j['question_text'] as String?) ?? '',
        explanation: j['explanation'] as String?,
        memoryTip: j['memory_tip'] as String?,
        options: ((j['options'] as List?) ?? const [])
            .map((e) => PackOption.fromJson(e as Map<String, dynamic>))
            .toList(),
        pairs: ((j['pairs'] as List?) ?? const [])
            .map((e) => PackPair.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  /// Version « affichable » (sans solutions), options mélangées.
  QuizQuestion toQuizQuestion({Random? rng}) {
    final r = rng ?? Random();
    final shuffled = [...options]..shuffle(r);
    final lefts = pairs.map((p) => p.left).toList()..shuffle(r);
    final rights = pairs.map((p) => p.right).toList()..shuffle(r);
    return QuizQuestion(
      id: id,
      format: format,
      difficulty: difficulty,
      questionText: questionText,
      codeSnippet: codeSnippet,
      options: [
        for (final o in shuffled) QuizOption(key: o.key, content: o.content)
      ],
      lefts: lefts,
      rights: rights,
    );
  }

  /// Corrige une réponse **localement** (même contrat que la RPC `check_answer`).
  AnswerResult check(Map<String, dynamic> answer) {
    bool correct = false;
    String? wrongExplanation;

    switch (format) {
      case 'drag_drop':
        final order = ((answer['order'] as List?) ?? const []).cast<String>();
        final expected = [...options]
          ..removeWhere((o) => o.correctOrder == null)
          ..sort((a, b) => a.correctOrder!.compareTo(b.correctOrder!));
        correct = order.length == expected.length;
        if (correct) {
          for (var i = 0; i < expected.length; i++) {
            if (expected[i].key != order[i]) {
              correct = false;
              break;
            }
          }
        }
      case 'match_pairs':
        final given = ((answer['pairs'] as List?) ?? const [])
            .cast<Map<String, dynamic>>();
        correct = given.length == pairs.length &&
            given.every((g) => pairs.any(
                (p) => p.left == g['left'] && p.right == g['right']));
      default: // formats à choix
        final key = answer['key'] as String?;
        final chosen = options.where((o) => o.key == key).toList();
        correct = chosen.isNotEmpty && chosen.first.isCorrect;
        if (!correct && chosen.isNotEmpty) {
          wrongExplanation = chosen.first.wrongExplanation;
        }
    }

    return AnswerResult(
      correct: correct,
      correctChoiceKeys: [
        for (final o in options)
          if (o.isCorrect) o.key
      ],
      explanation: explanation,
      memoryTip: memoryTip,
      wrongExplanation: wrongExplanation,
    );
  }
}

class PackOption {
  const PackOption({
    required this.key,
    required this.content,
    required this.isCorrect,
    this.correctOrder,
    this.wrongExplanation,
  });

  final String key;
  final String content;
  final bool isCorrect;
  final int? correctOrder;
  final String? wrongExplanation;

  factory PackOption.fromJson(Map<String, dynamic> j) => PackOption(
        key: j['key'] as String,
        content: (j['content'] as String?) ?? '',
        isCorrect: j['is_correct'] == true,
        correctOrder: (j['correct_order'] as num?)?.toInt(),
        wrongExplanation: j['wrong_explanation'] as String?,
      );
}

class PackPair {
  const PackPair({required this.left, required this.right});
  final String left;
  final String right;

  factory PackPair.fromJson(Map<String, dynamic> j) => PackPair(
        left: (j['left'] as String?) ?? '',
        right: (j['right'] as String?) ?? '',
      );
}

/// Pack complet d'un métier, indexé pour un accès rapide.
class OfflinePack {
  OfflinePack({
    required this.parcours,
    required this.lessonsByModule,
    required this.questionsByModule,
  });

  final Parcours parcours;
  final Map<String, LessonContent> lessonsByModule;
  final Map<String, List<PackQuestion>> questionsByModule;

  /// Index global question → PackQuestion (pour la correction locale).
  late final Map<String, PackQuestion> questionById = {
    for (final list in questionsByModule.values)
      for (final q in list) q.id: q,
  };

  factory OfflinePack.fromJson(Map<String, dynamic> j) {
    final prof = j['profession'] as Map<String, dynamic>;
    final profession = ProfessionInfo(
      id: prof['id'] as String,
      slug: prof['slug'] as String,
      name: (prof['name'] as String?) ?? (prof['slug'] as String),
    );

    final lessons = <String, LessonContent>{};
    final questions = <String, List<PackQuestion>>{};
    final levels = <LevelWithModules>[];

    for (final l in (j['levels'] as List? ?? const [])) {
      final level = l as Map<String, dynamic>;
      final modules = <ModuleInfo>[];
      for (final m in (level['modules'] as List? ?? const [])) {
        final mod = m as Map<String, dynamic>;
        final moduleId = mod['id'] as String;
        modules.add(ModuleInfo(
          id: moduleId,
          slug: mod['slug'] as String,
          title: (mod['title'] as String?) ?? '',
          sortOrder: (mod['sort_order'] as num?)?.toInt() ?? 0,
        ));
        final lesson = mod['lesson'] as Map<String, dynamic>?;
        if (lesson != null) {
          lessons[moduleId] = LessonContent(
            title: (lesson['title'] as String?) ?? '',
            durationMinutes: (lesson['duration'] as num?)?.toInt() ?? 3,
            cards: [
              for (final c in (lesson['cards'] as List? ?? const []))
                LessonCard(
                  order: ((c as Map<String, dynamic>)['order'] as num).toInt(),
                  type: c['type'] as String,
                  content: (c['content'] as String?) ?? '',
                ),
            ],
          );
        }
        questions[moduleId] = [
          for (final q in (mod['questions'] as List? ?? const []))
            PackQuestion.fromJson(q as Map<String, dynamic>),
        ];
      }
      levels.add(LevelWithModules(
        id: level['id'] as String,
        code: level['code'] as String,
        sortOrder: (level['sort_order'] as num?)?.toInt() ?? 0,
        modules: modules,
      ));
    }

    return OfflinePack(
      parcours: Parcours(profession: profession, levels: levels),
      lessonsByModule: lessons,
      questionsByModule: questions,
    );
  }
}
