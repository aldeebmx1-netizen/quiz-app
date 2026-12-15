// Data models: one question, and the user's answer to it.

class Question {
  final String text;
  final List<String> options;
  final int correctIndex;

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
  });
}

class AnswerRecord {
  final Question question;

  /// The option the user picked, or null if the time ran out.
  final int? selectedIndex;

  const AnswerRecord(this.question, this.selectedIndex);

  bool get isCorrect => selectedIndex == question.correctIndex;
}
