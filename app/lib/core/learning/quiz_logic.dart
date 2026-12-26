/// Quiz logic (Phase 4): user-defined question/answer pairs become
/// a multiple-choice quiz. The correct answer is mixed with up to
/// three distractors taken from the *other* questions of the same
/// path, so the quiz is scored automatically from real answers —
/// nothing is invented. Pure functions, unit-testable.
library;

import 'dart:math';

/// One question the user wrote (input to the quiz builder).
class QuizQuestionInput {
  const QuizQuestionInput({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// One built quiz item: the question, its shuffled choices, and the
/// index of the correct choice.
class BuiltQuizItem {
  const BuiltQuizItem({
    required this.question,
    required this.choices,
    required this.correctIndex,
  });

  final String question;
  final List<String> choices;
  final int correctIndex;
}

/// Builds a quiz from [questions], or null when a quiz cannot be
/// run honestly: fewer than 2 questions means there is nothing to
/// choose between, so the UI must say so instead of faking a quiz.
/// [seed] makes the shuffle deterministic (used by tests); pass null
/// for a fresh random order each attempt.
List<BuiltQuizItem>? buildQuiz(
  List<QuizQuestionInput> questions, {
  int? seed,
}) {
  if (questions.length < 2) return null;
  final random = seed == null ? Random() : Random(seed);
  final result = <BuiltQuizItem>[];
  for (var i = 0; i < questions.length; i++) {
    final correct = questions[i].answer;
    final distractors = <String>[];
    final pool = <String>[
      for (var j = 0; j < questions.length; j++)
        if (j != i) questions[j].answer,
    ];
    pool.shuffle(random);
    for (final d in pool) {
      if (distractors.length >= 3) break;
      if (d != correct && !distractors.contains(d)) {
        distractors.add(d);
      }
    }
    final choices = [...distractors, correct]..shuffle(random);
    result.add(
      BuiltQuizItem(
        question: questions[i].question,
        choices: choices,
        correctIndex: choices.indexOf(correct),
      ),
    );
  }
  return result;
}

/// Scores a quiz attempt: [selected] holds the chosen choice index
/// per item (null = unanswered, counts as wrong). Returns
/// (correct, total).
(int, int) scoreQuiz(
  List<BuiltQuizItem> items,
  List<int?> selected,
) {
  var correct = 0;
  for (var i = 0; i < items.length; i++) {
    if (i < selected.length && selected[i] == items[i].correctIndex) {
      correct++;
    }
  }
  return (correct, items.length);
}
