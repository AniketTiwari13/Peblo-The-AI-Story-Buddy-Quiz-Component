import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/models/quiz_model.dart';
import '../providers/quiz_provider.dart';
import '../states/quiz_state.dart';
import 'quiz_option_card.dart';

/// The quiz section that appears after narration completes.
/// Dynamically renders any number of options from [QuizModel].
class QuizSection extends ConsumerStatefulWidget {
  const QuizSection({super.key, required this.quiz});
  final QuizModel quiz;

  @override
  ConsumerState<QuizSection> createState() => _QuizSectionState();
}

class _QuizSectionState extends ConsumerState<QuizSection> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: AppDurations.confettiDuration,
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _handleOptionTap(int index) {
    ref.read(quizNotifierProvider.notifier).selectOption(index);
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizNotifierProvider);

    // Trigger confetti on correct answer
    ref.listen<QuizState>(quizNotifierProvider, (previous, next) {
      if (next is QuizCorrect) {
        _confettiController.play();
      }
    });

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Animate(
          effects: [
            FadeEffect(duration: 600.ms),
            SlideEffect(
              begin: const Offset(0, 0.4),
              end: Offset.zero,
              duration: 700.ms,
              curve: Curves.easeOutCubic,
            ),
          ],
          child: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(AppDimensions.radiusL),
              boxShadow: [
                BoxShadow(
                  color: AppColors.buddyPrimary.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quiz header
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.tertiaryGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            '?',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.paddingM),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.quizTitle,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppColors.buddyPrimary),
                          ),
                          Text(
                            AppStrings.quizSubtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textMedium),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  // Divider
                  Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.buddyPrimary, Colors.transparent],
                      ),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingL),
                  // Question text — fully dynamic from model
                  Text(
                    widget.quiz.question,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: AppDimensions.fontSizeL,
                          color: AppColors.textDark,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.paddingL),
                  // Dynamic options — renders ANY count without code changes
                  ...List.generate(widget.quiz.options.length, (index) {
                    final option = widget.quiz.options[index];
                    final isSelected = switch (quizState) {
                      QuizAnswering(selectedIndex: final i) => i == index,
                      QuizWrong(selectedIndex: final i) => i == index,
                      QuizCorrect(selectedIndex: final i) => i == index,
                      _ => false,
                    };
                    final isCorrect = switch (quizState) {
                      QuizCorrect() => option == widget.quiz.answer,
                      QuizCompleted() => option == widget.quiz.answer,
                      QuizRevealCorrect(correctIndex: final c) => c == index,
                      _ => false,
                    };
                    final isWrong = switch (quizState) {
                      QuizWrong(selectedIndex: final i) => i == index,
                      QuizRevealCorrect(wrongIndex: final w) => w == index,
                      _ => false,
                    };
                    final isDisabled = switch (quizState) {
                      QuizCorrect() => true,
                      QuizCompleted() => true,
                      QuizAnswering() => true,
                      _ => false,
                    };

                    return Animate(
                      effects: [
                        FadeEffect(
                          duration: 300.ms,
                          delay: Duration(
                            milliseconds: index * AppDurations.staggerOption.inMilliseconds,
                          ),
                        ),
                        SlideEffect(
                          begin: const Offset(0.3, 0),
                          end: Offset.zero,
                          duration: 400.ms,
                          delay: Duration(
                            milliseconds: index * AppDurations.staggerOption.inMilliseconds,
                          ),
                          curve: Curves.easeOutCubic,
                        ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppDimensions.paddingS,
                        ),
                        child: QuizOptionCard(
                          label: option,
                          index: index,
                          isSelected: isSelected,
                          isCorrect: isCorrect,
                          isWrong: isWrong,
                          isDisabled: isDisabled,
                          onTap: () => _handleOptionTap(index),
                        ),
                      ),
                    );
                  }),
                  // Feedback message
                  if (quizState is QuizCorrect || quizState is QuizCompleted)
                    const _FeedbackMessage(
                      message: AppStrings.correctAnswerMessage,
                      isCorrect: true,
                    ),
                  if (quizState is QuizWrong)
                    const _FeedbackMessage(
                      message: AppStrings.buddyEncouraging,
                      isCorrect: false,
                    ),
                  if (quizState is QuizRevealCorrect)
                    const _FeedbackMessage(
                      message: AppStrings.buddyEncouraging,
                      isCorrect: false,
                      showRetryHint: true,
                    ),
                ],
              ),
            ),
          ),
        ),
        // Confetti overlay
        RepaintBoundary(
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            particleDrag: 0.05,
            emissionFrequency: 0.08,
            numberOfParticles: 20,
            gravity: 0.2,
            colors: AppColors.confettiColors,
          ),
        ),
      ],
    );
  }
}

class _FeedbackMessage extends StatelessWidget {
  const _FeedbackMessage({
    required this.message,
    required this.isCorrect,
    this.showRetryHint = false,
  });

  final String message;
  final bool isCorrect;
  final bool showRetryHint;

  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: [
        FadeEffect(duration: 400.ms),
        ScaleEffect(
          begin: const Offset(0.8, 0.8),
          duration: 500.ms,
          curve: Curves.elasticOut,
        ),
      ],
      child: Container(
        margin: const EdgeInsets.only(top: AppDimensions.paddingM),
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        decoration: BoxDecoration(
          color: isCorrect
              ? AppColors.optionCorrect
              : AppColors.optionWrong,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          border: Border.all(
            color: isCorrect
                ? AppColors.optionBorderCorrect
                : AppColors.optionBorderWrong,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: isCorrect
                            ? Colors.white
                            : AppColors.errorRed,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            if (showRetryHint) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Tap any option to try again!",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.errorRed.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
