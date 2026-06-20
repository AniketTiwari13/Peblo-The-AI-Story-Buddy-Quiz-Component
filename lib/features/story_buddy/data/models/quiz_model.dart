import 'package:freezed_annotation/freezed_annotation.dart';

part 'quiz_model.freezed.dart';
part 'quiz_model.g.dart';

/// Data model representing a quiz question with options and the correct answer.
///
/// Designed to be data-driven: any number of options is supported.
/// The renderer never needs code changes for 3, 4, 5, or more options.
///
/// Example JSON:
/// ```json
/// {
///   "question": "What colour was Pip the Robot's lost gear?",
///   "options": ["Red", "Green", "Blue", "Yellow"],
///   "answer": "Blue"
/// }
/// ```
@freezed
abstract class QuizModel with _$QuizModel {
  const factory QuizModel({
    /// The question to display to the child.
    required String question,

    /// List of answer options. Supports any count (3, 4, 5+).
    required List<String> options,

    /// The correct answer string. Must match one of [options].
    required String answer,
  }) = _QuizModel;

  const QuizModel._();

  /// Deserialise from JSON (e.g. future backend response).
  factory QuizModel.fromJson(Map<String, dynamic> json) =>
      _$QuizModelFromJson(json);

  /// Validates the quiz data for rendering safety.
  bool get isValid =>
      question.isNotEmpty && options.isNotEmpty && answer.isNotEmpty;

  /// Returns true if [answer] exists in [options].
  bool get hasValidAnswer => options.contains(answer);

  /// The default quiz for this assignment.
  static QuizModel get defaultQuiz => const QuizModel(
        question: "What colour was Pip the Robot's lost gear?",
        options: ['Red', 'Green', 'Blue', 'Yellow'],
        answer: 'Blue',
      );
}
