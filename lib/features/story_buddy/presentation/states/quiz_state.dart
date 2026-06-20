/// All possible states of the quiz interaction.
sealed class QuizState {
  const QuizState();
}

/// Quiz is not yet visible (waiting for story to complete).
final class QuizHidden extends QuizState {
  const QuizHidden();
}

/// Quiz is shown but no answer selected yet.
final class QuizIdle extends QuizState {
  const QuizIdle();
}

/// User selected an option but hasn't received feedback yet.
final class QuizAnswering extends QuizState {
  const QuizAnswering({required this.selectedIndex});
  final int selectedIndex;
}

/// User selected the wrong answer.
final class QuizWrong extends QuizState {
  const QuizWrong({required this.selectedIndex});
  final int selectedIndex;
}

/// Wrong answer delay over — now revealing the correct answer.
final class QuizRevealCorrect extends QuizState {
  const QuizRevealCorrect({
    required this.wrongIndex,
    required this.correctIndex,
  });
  final int wrongIndex;
  final int correctIndex;
}

/// User selected the correct answer — celebration time!
final class QuizCorrect extends QuizState {
  const QuizCorrect({required this.selectedIndex, required this.feedbackMessage});
  final int selectedIndex;
  final String feedbackMessage;
}

/// Quiz is complete — success state shown.
final class QuizCompleted extends QuizState {
  const QuizCompleted({required this.feedbackMessage});
  final String feedbackMessage;
}

/// Quiz data failed to load.
final class QuizError extends QuizState {
  const QuizError({required this.message});
  final String message;
}
