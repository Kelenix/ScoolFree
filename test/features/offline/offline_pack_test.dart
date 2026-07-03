import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/offline/domain/offline_pack.dart';

void main() {
  group('PackQuestion.check — correction locale', () {
    final qcm = PackQuestion.fromJson({
      'id': 'q1',
      'format': 'qcm',
      'difficulty': 'facile',
      'question_text': 'Q ?',
      'explanation': 'Parce que.',
      'options': [
        {'key': 'a', 'content': 'A', 'is_correct': false, 'wrong_explanation': 'Non, car…'},
        {'key': 'b', 'content': 'B', 'is_correct': true},
      ],
    });

    test('choix correct', () {
      final r = qcm.check({'key': 'b'});
      expect(r.correct, isTrue);
      expect(r.correctChoiceKeys, ['b']);
      expect(r.explanation, 'Parce que.');
    });

    test('choix incorrect avec explication de l\'erreur', () {
      final r = qcm.check({'key': 'a'});
      expect(r.correct, isFalse);
      expect(r.wrongExplanation, 'Non, car…');
    });

    test('drag_drop : ordre exact requis', () {
      final drag = PackQuestion.fromJson({
        'id': 'q2',
        'format': 'drag_drop',
        'question_text': 'Ordonne',
        'options': [
          {'key': 'a', 'content': 'ligne A', 'is_correct': false, 'correct_order': 1},
          {'key': 'b', 'content': 'ligne B', 'is_correct': false, 'correct_order': 0},
        ],
      });
      expect(drag.check({'order': ['b', 'a']}).correct, isTrue);
      expect(drag.check({'order': ['a', 'b']}).correct, isFalse);
    });

    test('match_pairs : toutes les paires doivent correspondre', () {
      final pairs = PackQuestion.fromJson({
        'id': 'q3',
        'format': 'match_pairs',
        'question_text': 'Associe',
        'pairs': [
          {'left': '<p>', 'right': 'Paragraphe'},
          {'left': '<a>', 'right': 'Lien'},
        ],
      });
      expect(
        pairs.check({'pairs': [
          {'left': '<p>', 'right': 'Paragraphe'},
          {'left': '<a>', 'right': 'Lien'},
        ]}).correct,
        isTrue,
      );
      expect(
        pairs.check({'pairs': [
          {'left': '<p>', 'right': 'Lien'},
          {'left': '<a>', 'right': 'Paragraphe'},
        ]}).correct,
        isFalse,
      );
    });
  });

  test('OfflinePack.fromJson : indexation parcours/leçons/questions', () {
    final pack = OfflinePack.fromJson({
      'profession': {'id': 'p1', 'slug': 'dev', 'name': 'Dev'},
      'levels': [
        {
          'id': 'l1',
          'code': 'debutant',
          'sort_order': 0,
          'modules': [
            {
              'id': 'm1',
              'slug': '01-intro',
              'title': 'Intro',
              'sort_order': 1,
              'lesson': {
                'title': 'Leçon',
                'duration': 3,
                'cards': [
                  {'order': 1, 'type': 'text', 'content': 'Bonjour'},
                ],
              },
              'questions': [
                {
                  'id': 'q1',
                  'format': 'qcm',
                  'question_text': 'Q ?',
                  'options': [
                    {'key': 'a', 'content': 'A', 'is_correct': true},
                  ],
                },
              ],
            },
          ],
        },
      ],
    });

    expect(pack.parcours.profession.slug, 'dev');
    expect(pack.parcours.levels.single.modules.single.title, 'Intro');
    expect(pack.lessonsByModule['m1']?.cards.single.content, 'Bonjour');
    expect(pack.questionsByModule['m1']?.single.id, 'q1');
    expect(pack.questionById['q1'], isNotNull);

    // La version affichable ne fuit pas les solutions.
    final quizQ = pack.questionById['q1']!.toQuizQuestion();
    expect(quizQ.options.single.key, 'a');
  });
}
