import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_durations.dart';
import '../states/buddy_state.dart';

/// The AI buddy character — a cute blob robot.
/// Renders with PNG assets and flutter_animate.
/// Uses [RepaintBoundary] to isolate its paint operations from the rest of
/// the screen, preventing unnecessary full-screen repaints during animation.
///
/// The buddy images have an off-white background, so we clip them inside a
/// circular container with a matching gradient to blend seamlessly into the UI.
class AiBuddyWidget extends StatefulWidget {
  const AiBuddyWidget({
    super.key,
    required this.buddyState,
    this.size = AppDimensions.buddySize,
  });

  final BuddyState buddyState;
  final double size;

  @override
  State<AiBuddyWidget> createState() => _AiBuddyWidgetState();
}

class _AiBuddyWidgetState extends State<AiBuddyWidget>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: AppDurations.buddyFloat,
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: AppDurations.buddyPulse,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Semantics(
        label: 'Pip the robot buddy character',
        child: AnimatedBuilder(
          animation: Listenable.merge([_floatController, _pulseController]),
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value),
              child: _buildBuddyBody(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBuddyBody() {
    final isHappy = widget.buddyState == BuddyState.happy;
    final isSpeaking = widget.buddyState == BuddyState.speaking;
    final isEncouraging = widget.buddyState == BuddyState.encouraging;

    final String assetPath = switch (widget.buddyState) {
      BuddyState.happy => 'assets/images/buddy/buddy_happy.png',
      BuddyState.encouraging || BuddyState.sorry => 'assets/images/buddy/buddy_sad.png',
      _ => 'assets/images/buddy/buddy_default.png',
    };

    // Build the buddy with circular clipping to eliminate the square cutout
    Widget body = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Soft gradient background that blends with the app background
        gradient: RadialGradient(
          colors: [
            AppColors.buddyPrimary.withValues(alpha: 0.12),
            AppColors.buddyPrimary.withValues(alpha: 0.04),
            Colors.transparent,
          ],
          stops: const [0.0, 0.7, 1.0],
        ),
        // Subtle glow shadow for depth
        boxShadow: [
          BoxShadow(
            color: AppColors.buddyPrimary.withValues(alpha: 0.15),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: Container(
          color: Colors.white, // Solid white background hides the off-white asset edges
          padding: EdgeInsets.all(widget.size * 0.05),
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );

    if (isHappy) {
      body = body
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(
            begin: 1.0,
            end: 1.12,
            duration: AppDurations.buddyBounce,
            curve: Curves.elasticOut,
          );
    } else if (isSpeaking) {
      body = body
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(
            begin: 1.0,
            end: 1.05,
            duration: AppDurations.buddyPulse,
            curve: Curves.easeInOut,
          );
    } else if (isEncouraging) {
      body = body
          .animate(onPlay: (c) => c.repeat(reverse: true, count: 2))
          .rotate(
            begin: -0.05,
            end: 0.05,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
    }

    return body;
  }
}
