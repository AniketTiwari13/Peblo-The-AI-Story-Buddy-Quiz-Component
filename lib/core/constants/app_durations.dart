/// Animation duration constants used across the app.
abstract final class AppDurations {
  // ── Micro-interactions ─────────────────────────────────────────────────────
  static const Duration tapFeedback = Duration(milliseconds: 100);
  static const Duration buttonPress = Duration(milliseconds: 150);
  static const Duration optionSelect = Duration(milliseconds: 200);

  // ── Transitions ────────────────────────────────────────────────────────────
  static const Duration fadeIn = Duration(milliseconds: 400);
  static const Duration slideIn = Duration(milliseconds: 500);
  static const Duration cardReveal = Duration(milliseconds: 600);
  static const Duration quizReveal = Duration(milliseconds: 700);
  static const Duration successReveal = Duration(milliseconds: 800);

  // ── Staggered delays ───────────────────────────────────────────────────────
  static const Duration staggerBase = Duration(milliseconds: 100);
  static const Duration staggerOption = Duration(milliseconds: 80);

  // ── Buddy Animations ───────────────────────────────────────────────────────
  static const Duration buddyFloat = Duration(seconds: 2);
  static const Duration buddyPulse = Duration(milliseconds: 800);
  static const Duration buddyBounce = Duration(milliseconds: 600);
  static const Duration buddyState = Duration(milliseconds: 400);

  // ── Feedback Animations ────────────────────────────────────────────────────
  static const Duration shakeAnimation = Duration(milliseconds: 400);
  static const Duration correctPulse = Duration(milliseconds: 500);
  static const Duration confettiDuration = Duration(seconds: 4);

  // ── Debouncing ─────────────────────────────────────────────────────────────
  static const Duration tapDebounce = Duration(milliseconds: 400);
  static const Duration ttsRetryBase = Duration(seconds: 1);
}
