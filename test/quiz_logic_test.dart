import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/learning/quiz_logic.dart';

const _questions = <QuizQuestionInput>[
  QuizQuestionInput(question: '«ありがとう» یعنی چه؟', answer: 'ممنونم'),
  QuizQuestionInput(question: '«おはよう» یعنی چه؟', answer: 'صبح بخیر'),
  QuizQuestionInput(question: 'عدد ۳ به ژاپنی چیست؟', answer: 'さん'),
  QuizQuestionInput(question: '«さようなら» یعنی چه؟', answer: 'خداحافظ'),
];

void main() {
  group('buildQuiz', () {
    test('fewer than 2 questions cannot make a quiz', () {
      expect(buildQuiz([]), isNull);
      expect(
        buildQuiz([_questions.first]),
        isNull,
      );
    });

    test('every item has the correct answer among its choices', () {
      final quiz = buildQuiz(_questions, seed: 7)!;
      expect(quiz.length, 4);
      for (var i = 0; i < quiz.length; i++) {
        expect(
          quiz[i].choices[quiz[i].correctIndex],
          _questions[i].answer,
        );
        expect(quiz[i].choices.length, 4);
        expect(quiz[i].choices.toSet().length, 4);
      }
    });

    test('distractors come from the other questions only', () {
      final quiz = buildQuiz(_questions, seed: 7)!;
      for (var i = 0; i < quiz.length; i++) {
        final others = _questions
            .where((q) => q != _questions[i])
            .map((q) => q.answer)
            .toSet();
        for (final choice in quiz[i].choices) {
          expect(
            choice == _questions[i].answer || others.contains(choice),
            isTrue,
          );
        }
      }
    });

    test('same seed gives the same quiz (deterministic for tests)', () {
      final a = buildQuiz(_questions, seed: 42)!;
      final b = buildQuiz(_questions, seed: 42)!;
      for (var i = 0; i < a.length; i++) {
        expect(a[i].choices, b[i].choices);
        expect(a[i].correctIndex, b[i].correctIndex);
      }
    });

    test('two questions give two choices each', () {
      final quiz = buildQuiz(_questions.sublist(0, 2), seed: 1)!;
      expect(quiz.length, 2);
      expect(quiz[0].choices.length, 2);
    });
  });

  group('scoreQuiz', () {
    test('counts correct answers, unanswered counts as wrong', () {
      final quiz = buildQuiz(_questions, seed: 7)!;
      final selected = <int?>[
        quiz[0].correctIndex,
        (quiz[1].correctIndex + 1) % 4,
        null,
        quiz[3].correctIndex,
      ];
      expect(scoreQuiz(quiz, selected), (2, 4));
    });

    test('all correct scores full marks', () {
      final quiz = buildQuiz(_questions, seed: 7)!;
      final selected =
          quiz.map((q) => q.correctIndex as int?).toList();
      expect(scoreQuiz(quiz, selected), (4, 4));
    });
  });
}
