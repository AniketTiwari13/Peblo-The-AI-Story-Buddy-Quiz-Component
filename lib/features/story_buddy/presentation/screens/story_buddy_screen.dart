import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/datasources/story_local_datasource.dart';
import '../../data/models/quiz_model.dart';
import '../../data/models/story_model.dart';
import '../../data/services/quiz_factory.dart';
import '../providers/buddy_state_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/tts_provider.dart';
import '../states/quiz_state.dart';
import '../states/tts_state.dart';
import '../widgets/ai_buddy_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/quiz_section.dart';
import '../widgets/read_story_button.dart';
import '../widgets/story_card.dart';
import '../widgets/voice_selector.dart';

/// The main — and only — screen of the AI Story Buddy app.
///
/// Layout (top → bottom):
///   1. Background gradient + decorative stars
///   2. AI Buddy character (animated)
///   3. Buddy speech bubble
///   4. Story Card
///   5. "Read Me a Story" button
///   6. TTS error state (conditional)
///   7. Quiz section (appears after narration completes)
///   8. Success state (appears after correct answer)
class StoryBuddyScreen extends ConsumerStatefulWidget {
  const StoryBuddyScreen({super.key});

  @override
  ConsumerState<StoryBuddyScreen> createState() => _StoryBuddyScreenState();
}

class _StoryBuddyScreenState extends ConsumerState<StoryBuddyScreen>
    with WidgetsBindingObserver {
  StoryModel? _story;
  QuizModel? _quiz;
  bool _isDataLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Stop TTS when app is backgrounded or paused
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      final ttsState = ref.read(ttsNotifierProvider);
      if (ttsState.isPlaying) {
        ref.read(ttsNotifierProvider.notifier).stop();
      }
    }
  }

  Future<void> _loadData() async {
    try {
      const datasource = StoryLocalDatasource();
      final results = await Future.wait([
        datasource.fetchStory(),
        datasource.fetchQuiz(),
      ]);
      if (mounted) {
        setState(() {
          _story = results[0] as StoryModel;
          _quiz = results[1] as QuizModel;
          _isDataLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDataLoading = false);
      }
    }
  }

  Future<void> _onPlayOrRestart() async {
    final story = _story;
    if (story == null) return;
    await ref.read(ttsNotifierProvider.notifier).readStory(story.content);
  }

  Future<void> _onPause() async {
    await ref.read(ttsNotifierProvider.notifier).pause();
  }

  Future<void> _onResume() async {
    await ref.read(ttsNotifierProvider.notifier).resume();
  }

  Future<void> _onRestart() async {
    final story = _story;
    if (story == null) return;
    
    // Hide the quiz
    ref.read(quizNotifierProvider.notifier).reset();
    
    // Generate a fresh random quiz for this run
    setState(() {
      _quiz = QuizFactory.generateQuiz(story);
    });

    await ref.read(ttsNotifierProvider.notifier).restart(story.content);
  }

  void _onRetry() {
    final story = _story;
    if (story != null) {
      ref.read(ttsNotifierProvider.notifier).retry(story.content);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ttsState = ref.watch(ttsNotifierProvider);
    final quizState = ref.watch(quizNotifierProvider);
    final buddyState = ref.watch(buddyStateProvider);

    // Reveal quiz when TTS completes
    ref.listen<TtsState>(ttsNotifierProvider, (previous, next) {
      if (next.isCompleted && previous?.isCompleted != true) {
        final quiz = _quiz;
        if (quiz != null && quiz.isValid) {
          ref.read(quizNotifierProvider.notifier).revealQuiz(quiz);
        }
      }
    });

    // Listen for TTS warnings (e.g. ElevenLabs fallback) and show a Snackbar
    ref.listen<String?>(ttsWarningProvider, (previous, next) {
      if (next != null) {
        // Clear the provider so we can show the same message again later if needed
        Future.microtask(() => ref.read(ttsWarningProvider.notifier).state = null);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.white),
                const SizedBox(width: AppDimensions.paddingM),
                Expanded(
                  child: Text(
                    next,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            ),
            margin: const EdgeInsets.all(AppDimensions.paddingM),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    });

    final showQuiz = quizState is! QuizHidden;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.buddyPrimary),
          onPressed: () {
            // Unused back button as per mockup
          },
        ),
        title: const Text(
          AppStrings.screenTitle,
          style: TextStyle(
            color: AppColors.textOlive,
            fontWeight: FontWeight.w900,
            fontSize: 22,
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
        shadowColor: Colors.black.withValues(alpha: 0.1),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
      body: _isDataLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.buddyPrimary),
            )
          : Stack(
              children: [
                // ── Main Scrollable Content ──────────────────────────────────
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                    left: AppDimensions.paddingM,
                    right: AppDimensions.paddingM,
                    top: AppDimensions.paddingM,
                    bottom: AppDimensions.paddingXL * 4,
                  ),
                  child: Column(
                    children: [
                      // Space reserved for the floating Buddy header
                      const SizedBox(height: 130),

                      // ── Play/Pause/Resume Action Button ────────────────────
                      ReadStoryButton(
                        ttsState: ttsState,
                        onPlay: _onPlayOrRestart,
                        onPause: _onPause,
                        onResume: _onResume,
                        onRestart: _onRestart,
                      ),
                      const SizedBox(height: AppDimensions.paddingL),

                      // ── Voice Selector ───────────────────────────────
                      const VoiceSelector(),
                      const SizedBox(height: AppDimensions.paddingM),

                      // ── Story Card (Index-Based Word Highlighting) ─────────
                      StoryCard(
                        story: _story,
                        highlightedWordIndex: ttsState.highlightedWordIndex,
                      ),

                      // ── Error State ────────────────────────────────────────
                      if (ttsState.isFailed) ...[
                        const SizedBox(height: AppDimensions.paddingM),
                        ErrorStateWidget(
                          message: ttsState.errorMessage ??
                              AppStrings.ttsGenericError,
                          canRetry: ttsState.canRetry,
                          onRetry: _onRetry,
                        ),
                      ],

                      // ── Quiz Section ───────────────────────────────────────
                      if (showQuiz && _quiz != null && !ttsState.isFailed) ...[
                        const SizedBox(height: AppDimensions.paddingL),
                        QuizSection(quiz: _quiz!),
                      ],
                    ],
                  ),
                ),

                // ── Floating Sticky Buddy Layer (Unified Container) ──────────
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Unified buddy container with frosted background
                      Container(
                        padding: const EdgeInsets.only(
                          left: AppDimensions.paddingM,
                          right: AppDimensions.paddingM,
                          top: AppDimensions.paddingS,
                          bottom: AppDimensions.paddingS,
                        ),
                        decoration: BoxDecoration(
                          // Soft gradient background matching the app theme
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.background,
                              AppColors.background.withValues(alpha: 0.97),
                            ],
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AiBuddyWidget(
                              buddyState: buddyState,
                              size: 80,
                            ),
                            const SizedBox(width: AppDimensions.paddingS),
                            Expanded(
                              child: _SpeechBubble(
                                ttsState: ttsState,
                                quizState: quizState,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Gradient fade for smooth scroll transition
                      Container(
                        height: 20,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.background.withValues(alpha: 0.97),
                              AppColors.background.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Active: Library
          Container(
            decoration: BoxDecoration(
              color: AppColors.primaryYellow,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_stories,
                  color: AppColors.textOnYellow,
                  size: 20,
                ),
                SizedBox(width: 6),
                Text(
                  'Library',
                  style: TextStyle(
                    color: AppColors.textOnYellow,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Inactive: My Buddy
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.face,
                color: AppColors.textOlive,
                size: 20,
              ),
              SizedBox(height: 2),
              Text(
                'My Buddy',
                style: TextStyle(
                  color: AppColors.textOlive,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          // Inactive: Badges
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.workspace_premium,
                color: AppColors.textOlive,
                size: 20,
              ),
              SizedBox(height: 2),
              Text(
                'Badges',
                style: TextStyle(
                  color: AppColors.textOlive,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Speech bubble next to the buddy showing contextual messages.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({
    required this.ttsState,
    required this.quizState,
  });

  final TtsState ttsState;
  final QuizState quizState;

  String get _message {
    final qState = quizState;
    if (qState is QuizCompleted) {
      return qState.feedbackMessage;
    }
    if (qState is QuizCorrect) {
      return qState.feedbackMessage;
    }
    if (qState is QuizWrong || qState is QuizRevealCorrect) {
      return AppStrings.buddyEncouraging;
    }
    if (ttsState.isLoading) return AppStrings.ttsLoading;
    if (ttsState.isPlaying) return AppStrings.buddySpeaking;
    if (ttsState.isFailed) return AppStrings.buddyError;
    return AppStrings.buddyReadyToRead;
  }

  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: [FadeEffect(duration: 400.ms)],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM,
          vertical: AppDimensions.paddingS + 2,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
          border: Border.all(
            color: AppColors.secondaryBlue.withValues(alpha: 0.12),
            width: 1.5,
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            _message,
            key: ValueKey(_message),
            textAlign: TextAlign.left,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
          ),
        ),
      ),
    );
  }
}
