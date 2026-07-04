import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/quiz/domain/quiz_models.dart';

void main() {
  group('QuizQuestion.fromJson', () {
    test('format à choix : options parsées, classé isChoice', () {
      final q = QuizQuestion.fromJson({
        'id': 'q1',
        'format': 'qcm',
        'difficulty': 'facile',
        'question_text': 'Question ?',
        'code_snippet': null,
        'options': [
          {'key': 'a', 'content': 'Réponse A'},
          {'key': 'b', 'content': 'Réponse B'},
        ],
      });
      expect(q.isChoice, isTrue);
      expect(q.isDrag, isFalse);
      expect(q.options.length, 2);
      expect(q.options.first.key, 'a');
    });

    test('match_pairs : lefts/rights parsés', () {
      final q = QuizQuestion.fromJson({
        'id': 'q2',
        'format': 'match_pairs',
        'difficulty': 'moyen',
        'question_text': 'Associe',
        'lefts': ['<h1>', '<p>'],
        'rights': ['Titre', 'Paragraphe'],
      });
      expect(q.isPairs, isTrue);
      expect(q.lefts, ['<h1>', '<p>']);
      expect(q.rights.length, 2);
    });
  });

  group('QuizQuestion — classification des 7 formats (INTAKE 1.4)', () {
    QuizQuestion make(String format) => QuizQuestion.fromJson({
          'id': 'q',
          'format': format,
          'question_text': 'Q ?',
        });

    for (final format in const [
      'qcm',
      'vrai_faux',
      'fill_blank',
      'spot_output',
      'bug_hunting',
    ]) {
      test('$format → format à choix (isChoice)', () {
        final q = make(format);
        expect(q.isChoice, isTrue, reason: '$format doit être à choix');
        expect(q.isDrag, isFalse);
        expect(q.isPairs, isFalse);
      });
    }

    test('drag_drop → isDrag (et pas à choix)', () {
      final q = make('drag_drop');
      expect(q.isDrag, isTrue);
      expect(q.isChoice, isFalse);
      expect(q.isPairs, isFalse);
    });

    test('match_pairs → isPairs (et pas à choix)', () {
      final q = make('match_pairs');
      expect(q.isPairs, isTrue);
      expect(q.isChoice, isFalse);
      expect(q.isDrag, isFalse);
    });

    test('code_snippet parsé pour spot_output', () {
      final q = QuizQuestion.fromJson({
        'id': 'q',
        'format': 'spot_output',
        'question_text': 'Quelle sortie ?',
        'code_snippet': 'console.log(1 + 1);',
        'options': [
          {'key': 'a', 'content': '2'},
          {'key': 'b', 'content': '11'},
        ],
      });
      expect(q.codeSnippet, 'console.log(1 + 1);');
      expect(q.isChoice, isTrue);
      expect(q.options.length, 2);
    });

    test('drag_drop : options = lignes de code, difficulté par défaut', () {
      final q = QuizQuestion.fromJson({
        'id': 'q',
        'format': 'drag_drop',
        'question_text': 'Réordonne',
        'options': [
          {'key': '1', 'content': 'const x = 1;'},
          {'key': '2', 'content': 'return x;'},
        ],
      });
      expect(q.isDrag, isTrue);
      expect(q.options.length, 2);
      expect(q.difficulty, 'facile'); // repli quand absent
    });
  });

  group('AnswerResult.fromJson', () {
    test('correct avec clés correctes et explication', () {
      final r = AnswerResult.fromJson({
        'correct': true,
        'correct_answer': ['b'],
        'explanation': 'Parce que...',
        'memory_tip': 'Astuce',
        'wrong_explanation': null,
      });
      expect(r.correct, isTrue);
      expect(r.correctChoiceKeys, ['b']);
      expect(r.explanation, 'Parce que...');
    });

    test('incorrect', () {
      final r = AnswerResult.fromJson({'correct': false, 'correct_answer': null});
      expect(r.correct, isFalse);
      expect(r.correctChoiceKeys, isEmpty);
    });
  });
}
