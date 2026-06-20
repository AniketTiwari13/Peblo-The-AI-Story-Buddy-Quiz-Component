import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

/// A single quiz option card with four visual states:
/// default, selected, correct, wrong.
///
/// The shake animation on [isWrong] is implemented here using
/// flutter_animate's ShakeEffect.
class QuizOptionCard extends StatelessWidget {
  const QuizOptionCard({
    super.key,
    required this.label,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.isWrong,
    required this.isDisabled,
    required this.onTap,
  });

  final String label;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final bool isDisabled;
  final VoidCallback onTap;

  Color get _backgroundColor {
    if (isCorrect) return AppColors.optionCorrect;
    if (isWrong) return AppColors.optionWrong;
    if (isSelected) return AppColors.optionSelected;
    return AppColors.optionDefault;
  }

  Color get _borderColor {
    if (isCorrect) return AppColors.optionBorderCorrect;
    if (isWrong) return AppColors.optionBorderWrong;
    if (isSelected) return AppColors.optionBorderSelected;
    return AppColors.optionBorderDefault;
  }

  Color get _textColor {
    if (isCorrect) return Colors.white;
    if (isWrong) return AppColors.errorRed;
    if (isSelected) return AppColors.buddyPrimary;
    return AppColors.textDark;
  }

  @override
  Widget build(BuildContext context) {
    Widget card = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(
        minHeight: AppDimensions.optionHeight,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(
          color: _borderColor,
          width: AppDimensions.optionBorderWidth,
        ),
        boxShadow: isSelected || isCorrect
            ? [
                BoxShadow(
                  color: _borderColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          splashColor: AppColors.buddyPrimary.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingM,
              vertical: AppDimensions.paddingM,
            ),
            child: Row(
              children: [
                // Option letter badge
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCorrect ? Colors.white : _borderColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      String.fromCharCode(65 + index), // A, B, C, D...
                      style: TextStyle(
                        color: isCorrect ? AppColors.optionCorrect : _textColor,
                        fontWeight: FontWeight.w800,
                        fontSize: AppDimensions.fontSizeS,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingM),
                // Option text — fully from model
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _textColor,
                          fontWeight: isSelected || isCorrect || isWrong
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                  ),
                ),
                if (isCorrect) ...[
                  const SizedBox(width: AppDimensions.paddingS),
                  const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 24,
                  ),
                ] else if (isWrong) ...[
                  const SizedBox(width: AppDimensions.paddingS),
                  const Icon(
                    Icons.cancel,
                    color: AppColors.errorRed,
                    size: 24,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    // Apply shake animation on wrong answer
    if (isWrong) {
      card = card
          .animate()
          .shake(
            duration: const Duration(milliseconds: 400),
            hz: 4,
            offset: const Offset(10, 0),
            curve: Curves.easeInOut,
          );
    }

    // Apply scale pulse on correct answer
    if (isCorrect) {
      card = card
          .animate()
          .scale(
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.03, 1.03),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          )
          .then()
          .scale(
            begin: const Offset(1.03, 1.03),
            end: const Offset(1.0, 1.0),
            duration: const Duration(milliseconds: 200),
          );
    }

    return Semantics(
      label: 'Quiz option ${String.fromCharCode(65 + index)}: $label',
      button: true,
      child: card,
    );
  }
}
