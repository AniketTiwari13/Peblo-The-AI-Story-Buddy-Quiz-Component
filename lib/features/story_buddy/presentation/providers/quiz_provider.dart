import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/haptic_service.dart';
import '../../data/datasources/story_local_datasource.dart';
import '../../data/models/quiz_model.dart';
import '../../domain/services/quiz_feedback_service.dart';
import '../states/buddy_state.dart';
import '../states/quiz_state.dart';
import 'buddy_state_provider.dart';

part 'quiz_provider.g.dart';

/// Provides the local datasource.
@riverpod
StoryLocalDatasource storyDatasource(Ref ref) =>
    const StoryLocalDatasource();

/// Manages the loaded quiz model.
@riverpod
Future<QuizModel> quizData(Ref ref) async {
  final datasource = ref.watch(storyDatasourceProvider);
  return datasource.fetchQuiz();
}

/// Manages quiz interaction state (answering, feedback, completion).
@riverpod
class QuizNotifier extends _$QuizNotifier {
  QuizModel? _quiz;

  @override
  QuizState build() => const QuizHidden();

  /// Called when story narration completes — reveals the quiz.
  void revealQuiz(QuizModel quiz) {
    _quiz = quiz;
    state = const QuizIdle();
  }

  /// Called when the user taps an option.
  /// Validates the answer and transitions state accordingly.
  void selectOption(int index) {
    final quiz = _quiz;
    if (quiz == null) return;

    if (state is QuizRevealCorrect) {
      state = const QuizIdle();
      ref.read(buddyStateProvider.notifier).setState(BuddyState.idle);
      return;
    }

    // Prevent taps in non-answerable states
    if (state is! QuizIdle) return;

    state = QuizAnswering(selectedIndex: index);

    final selectedOption = quiz.options[index];
    final isCorrect = selectedOption == quiz.answer;

    if (isCorrect) {
      final feedback = QuizFeedbackService.generatePositiveFeedback(quiz);
      state = QuizCorrect(selectedIndex: index, feedbackMessage: feedback);
      ref.read(buddyStateProvider.notifier).setState(BuddyState.happy);
      HapticService.celebration();

      // Transition to completed after celebration
      Future<void>.delayed(const Duration(seconds: 4), () {
        if (state is QuizCorrect) {
          state = QuizCompleted(feedbackMessage: feedback);
        }
      });
    } else {
      state = QuizWrong(selectedIndex: index);
      ref.read(buddyStateProvider.notifier).setState(BuddyState.encouraging);
      HapticService.error();

      // Allow re-attempt after 5.5 seconds delay by showing correct answer
      Future<void>.delayed(const Duration(milliseconds: 5500), () {
        if (state is QuizWrong) {
          final correctOptionIndex = quiz.options.indexOf(quiz.answer);
          state = QuizRevealCorrect(
            wrongIndex: index,
            correctIndex: correctOptionIndex >= 0 ? correctOptionIndex : 0,
          );
        }
      });
    }
  }

  /// Resets the quiz for replay.
  void reset() {
    _quiz = null;
    state = const QuizHidden();
    ref.read(buddyStateProvider.notifier).setState(BuddyState.idle);
  }

  /// Called when quiz data fails to load.
  void setError() {
    state = const QuizError(message: AppStrings.quizNotReady);
  }
}
