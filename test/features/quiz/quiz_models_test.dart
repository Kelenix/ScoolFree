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
