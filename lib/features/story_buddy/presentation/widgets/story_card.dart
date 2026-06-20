import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../data/models/story_model.dart';

/// Displays the story text in a styled, kid-friendly card.
/// Supports index-based word highlighting for read-along narration.
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    this.story,
    this.highlightedWordIndex,
  });

  final StoryModel? story;

  /// The index of the word token currently being spoken (null = none).
  final int? highlightedWordIndex;

  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: [
        FadeEffect(duration: 500.ms),
        SlideEffect(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        ),
      ],
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(
            color: AppColors.cardBorder,
            width: 4.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: story == null
              ? const SizedBox.shrink()
              : _buildHighlightedText(context, story!.content),
        ),
      ),
    );
  }

  Widget _buildHighlightedText(BuildContext context, String text) {
    // Tokenize the story text into indexed words
    final words = text.split(RegExp(r'\s+'));

    return Wrap(
      spacing: 4.0,
      runSpacing: 4.0,
      children: List.generate(words.length, (index) {
        final word = words[index];
        final isHighlighted = highlightedWordIndex == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 1.0),
          decoration: BoxDecoration(
            color: isHighlighted
                ? AppColors.primaryYellow.withValues(alpha: 0.5)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            word,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textDark,
                  height: 1.5,
                  fontSize: AppDimensions.fontSizeM,
                  fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w500,
                ),
          ),
        );
      }),
    );
  }
}
