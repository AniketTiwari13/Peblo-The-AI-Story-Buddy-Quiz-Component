import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../states/tts_state.dart';

/// The primary CTA button for triggering story narration.
/// Handles idle, loading, playing, and disabled states.
class ReadStoryButton extends StatefulWidget {
  const ReadStoryButton({
    super.key,
    required this.ttsState,
    required this.onPlay,
    required this.onPause,
    required this.onResume,
    required this.onRestart,
  });

  final TtsState ttsState;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onRestart;

  @override
  State<ReadStoryButton> createState() => _ReadStoryButtonState();
}

class _ReadStoryButtonState extends State<ReadStoryButton> {
  // We use maps to track pressed state for each action button
  final Map<String, bool> _pressedStates = {};

  void _handleTapDown(String action) {
    setState(() => _pressedStates[action] = true);
  }

  void _handleTapUp(String action, VoidCallback callback) {
    setState(() => _pressedStates[action] = false);
    if (!widget.ttsState.isLoading) callback();
  }

  void _handleTapCancel(String action) {
    setState(() => _pressedStates[action] = false);
  }

  bool _isPressed(String action) => _pressedStates[action] == true;

  @override
  Widget build(BuildContext context) {
    final state = widget.ttsState;

    return Animate(
      key: ValueKey(state.status), // Animate when state changes
      effects: [
        FadeEffect(duration: 300.ms),
        SlideEffect(begin: const Offset(0, 0.1), end: Offset.zero, duration: 300.ms),
      ],
      child: _buildButtonContent(state),
    );
  }

  Widget _buildButtonContent(TtsState state) {
    if (state.isLoading) {
      return _buildMainButton(
        label: AppStrings.ttsLoading,
        icon: Icons.hourglass_empty,
        action: 'loading',
        callback: () {},
        isDisabled: true,
        showSpinner: true,
      );
    }

    if (state.isPlaying) {
      return _buildMainButton(
        label: 'Pause Story',
        icon: Icons.pause,
        action: 'pause',
        callback: widget.onPause,
        color: AppColors.buttonPrimaryDark,
      );
    }

    if (state.isPaused) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildMainButton(
            label: 'Resume Story',
            icon: Icons.play_arrow,
            action: 'resume',
            callback: widget.onResume,
          ),
          const SizedBox(width: AppDimensions.paddingM),
          _buildSecondaryButton(
            label: 'Restart',
            icon: Icons.refresh,
            action: 'restart',
            callback: widget.onRestart,
          ),
        ],
      );
    }

    if (state.isCompleted) {
      return _buildMainButton(
        label: 'Read Again',
        icon: Icons.refresh,
        action: 'restart',
        callback: widget.onRestart,
      );
    }

    // Idle
    return _buildMainButton(
      label: 'Read Story',
      icon: Icons.play_arrow,
      action: 'play',
      callback: widget.onPlay,
    );
  }

  Widget _buildMainButton({
    required String label,
    required IconData icon,
    required String action,
    required VoidCallback callback,
    bool isDisabled = false,
    bool showSpinner = false,
    Color? color,
  }) {
    final isPressed = _isPressed(action);
    final bgColor = color ?? AppColors.buttonPrimary;

    return GestureDetector(
      onTapDown: (_) => _handleTapDown(action),
      onTapUp: (_) => _handleTapUp(action, callback),
      onTapCancel: () => _handleTapCancel(action),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(0, isPressed ? 4 : 0, 0),
        height: AppDimensions.buttonHeight,
        constraints: const BoxConstraints(minWidth: AppDimensions.buttonMinWidth),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingXL),
        decoration: BoxDecoration(
          color: isDisabled ? AppColors.textHint : bgColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
          border: Border.all(
            color: AppColors.buddyPrimary.withValues(alpha: 0.15),
            width: 2,
          ),
          boxShadow: isDisabled || isPressed
              ? null
              : [
                  BoxShadow(
                    color: AppColors.buddyPrimary.withValues(alpha: 0.15),
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showSpinner) ...[
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.buttonPrimaryText),
                ),
              ),
            ] else ...[
              Icon(icon, color: AppColors.buttonPrimaryText, size: 28),
            ],
            const SizedBox(width: AppDimensions.paddingS),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.buttonPrimaryText,
                    fontSize: AppDimensions.fontSizeM,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryButton({
    required String label,
    required IconData icon,
    required String action,
    required VoidCallback callback,
  }) {
    final isPressed = _isPressed(action);

    return GestureDetector(
      onTapDown: (_) => _handleTapDown(action),
      onTapUp: (_) => _handleTapUp(action, callback),
      onTapCancel: () => _handleTapCancel(action),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(0, isPressed ? 4 : 0, 0),
        height: AppDimensions.buttonHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
          border: Border.all(
            color: AppColors.buddyPrimary.withValues(alpha: 0.2),
            width: 2,
          ),
          boxShadow: isPressed
              ? null
              : [
                  BoxShadow(
                    color: AppColors.buddyPrimary.withValues(alpha: 0.1),
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.buddyPrimary, size: 24),
            const SizedBox(width: AppDimensions.paddingS),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.buddyPrimary,
                    fontSize: AppDimensions.fontSizeM,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
