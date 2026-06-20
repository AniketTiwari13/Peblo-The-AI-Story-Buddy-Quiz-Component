/// Visual states for the AI buddy character.
/// Drives which animation the buddy widget plays.
enum BuddyState {
  /// Default floating/breathing idle animation.
  idle,

  /// Animated during TTS narration (pulse/glow).
  speaking,

  /// Celebration animation after correct quiz answer.
  happy,

  /// Encouraging animation after wrong quiz answer.
  encouraging,

  /// Sympathetic state during error.
  sorry,
}
