/// All string literals used in the app.
/// Never hardcode strings directly in widgets — use this class.
abstract final class AppStrings {
  // ── Story ──────────────────────────────────────────────────────────────────
  static const String storyTitle = 'The Adventure of Pip';
  static const String storyContent =
      'Once upon a time, a clever little robot named Pip lost his shiny blue '
      'gear in the Whispering Woods. He searched high and low, asking the '
      'talking trees and friendly fireflies for help. Finally, a wise old owl '
      'spotted the gear glimmering near the moonlit stream. "Your gear is '
      'where the water sings!" hooted the owl. Pip rushed over, found his '
      'precious gear, and danced all the way home under the stars!';

  // ── Screen ─────────────────────────────────────────────────────────────────
  static const String screenTitle = 'Story Time';

  // ── Buddy ──────────────────────────────────────────────────────────────────
  static const String buddyName = 'Pip';
  static const String buddyGreeting = "Hi! I'm Pip! 🤖";
  static const String buddyReadyToRead = 'Hi! Ready for a story?';
  static const String buddySpeaking = 'Telling your story...';
  static const String buddyHappy = 'You got it! You\'re a space explorer expert!';
  static const String buddyEncouraging = 'Oh no! Let\'s try that again.';
  static const String buddyError = 'Oops! Something went wrong!';

  // ── Buttons ────────────────────────────────────────────────────────────────
  static const String playStoryButton = '▶  Play Story';
  static const String pauseStoryButton = '⏸  Pause Story';
  static const String readStoryButton = 'Read Me a Story';
  static const String retryButton = '🔄 Try Again';
  static const String stopButton = '⏹ Stop';
  static const String listenAgainButton = '🎧 Listen Again';

  // ── Quiz ───────────────────────────────────────────────────────────────────
  static const String quizTitle = 'Pop Quiz! 🎈';
  static const String quizSubtitle = 'Did you listen carefully?';
  static const String correctAnswerMessage = '🎉 Amazing! You got it right!';
  static const String wrongAnswerMessage = '💪 Oh no! That\'s not right.';
  static const String wrongAnswerHint = 'Let\'s see the correct answer...';
  static const String quizComplete = '🌟 You\'re a Story Star!';

  // ── Error Messages (child-friendly) ────────────────────────────────────────
  static const String ttsNotAvailable =
      'Oops! Story reading isn\'t available right now.';
  static const String ttsLanguageNotSupported =
      'We can\'t read stories in this language yet.';
  static const String ttsTakingTooLong =
      'Taking a bit longer... Let\'s try again!';
  static const String ttsPlaybackStopped =
      'The story paused. Want to hear it again?';
  static const String ttsGenericError = 'Oops! My voice box is a little sleepy.\nCan you try again?';
  static const String ttsNetworkError = 'Uh oh! We need the internet to load\nmy premium voices. Check your connection!';
  static const String ttsMaxRetriesReached = 'I tried really hard, but my voice\nisn\'t working right now. Try a different voice!';
  static const String quizNotReady = 'Hold your horses! The quiz will\nappear after the story is over.';
  static const String unknownError =
      'Something went a little sideways. Let\'s try again!';

  // ── Loading ────────────────────────────────────────────────────────────────
  static const String ttsLoading = 'Getting ready to read...';
  static const String ttsPlaying = 'Reading the story...';

  // ── Bottom Nav ─────────────────────────────────────────────────────────────
  static const String navLibrary = 'Library';
  static const String navMyBuddy = 'My Buddy';
  static const String navBadges = 'Badges';

  // ── Semantic Labels (Accessibility) ────────────────────────────────────────
  static const String semReadButton = 'Read me a story button';
  static const String semRetryButton = 'Try again button';
  static const String semBuddyCharacter = 'Pip the robot buddy character';
  static const String semQuizOption = 'Quiz option';
  static const String semConfetti = 'Celebration confetti';
}
