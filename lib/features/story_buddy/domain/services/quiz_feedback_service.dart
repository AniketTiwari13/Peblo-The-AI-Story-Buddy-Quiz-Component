import 'dart:math';
import '../../data/models/quiz_model.dart';

/// Generates dynamic, context-aware positive feedback for correct quiz answers.
class QuizFeedbackService {
  static final _random = Random();

  static const _genericPraises = [
    "Perfect! You listened closely.",
    "Spot on! Great listening.",
    "Amazing! You got it right away!",
    "You got it! You have a great memory.",
    "That's exactly right. Great job!",
  ];

  /// Generates a varied, story-aware positive response based on the quiz data.
  static String generatePositiveFeedback(QuizModel quiz) {
    final answerLower = quiz.answer.toLowerCase();
    final questionLower = quiz.question.toLowerCase();

    // 1. Color-based contextual feedback
    final colors = ['red', 'blue', 'green', 'yellow', 'purple', 'orange', 'pink'];
    for (final color in colors) {
      if (answerLower.contains(color)) {
        return "Yes! You remembered the color $color.";
      }
    }

    // 2. Character / Story-based contextual feedback
    if (questionLower.contains('pip') || answerLower.contains('pip')) {
      return "You've got it! Pip would be so proud.";
    }

    if (questionLower.contains('gear') || answerLower.contains('gear')) {
      return "Yes! You found the missing gear!";
    }

    if (questionLower.contains('woods') || answerLower.contains('woods')) {
      return "Great listening! You know your way around the woods.";
    }
    
    if (questionLower.contains('owl') || answerLower.contains('owl')) {
      return "Exactly right! You remembered the wise old owl.";
    }

    // 3. Clue / Find based feedback
    if (questionLower.contains('where') || questionLower.contains('find')) {
      return "Great listening! You found the right clue.";
    }

    // 4. Fallback to varied generic praise
    return _genericPraises[_random.nextInt(_genericPraises.length)];
  }
}
