/// Data-driven model for a single quiz question.
///
/// Built so it can render ANY number of options (3, 4, 5, ...) and any
/// question/answer text without a single code change in the UI layer.
/// The UI never hardcodes option count — it just maps over [options].
class QuizModel {
  final String question;
  final List<String> options;
  final String answer;

  const QuizModel({
    required this.question,
    required this.options,
    required this.answer,
  });

  /// Parses a backend-shaped JSON map, e.g.:
  /// {
  ///   "question": "What colour was Pip the Robot's lost gear?",
  ///   "options": ["Red", "Green", "Blue", "Yellow"],
  ///   "answer": "Blue"
  /// }
  factory QuizModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>?) ?? const [];
    final options = rawOptions.map((e) => e.toString()).toList();

    final question = (json['question'] ?? '').toString();
    final answer = (json['answer'] ?? '').toString();

    assert(options.isNotEmpty, 'QuizModel requires at least one option');
    assert(question.isNotEmpty, 'QuizModel requires a question');

    return QuizModel(question: question, options: options, answer: answer);
  }

  Map<String, dynamic> toJson() => {
        'question': question,
        'options': options,
        'answer': answer,
      };

  bool isCorrect(String selected) =>
      selected.trim().toLowerCase() == answer.trim().toLowerCase();
}
