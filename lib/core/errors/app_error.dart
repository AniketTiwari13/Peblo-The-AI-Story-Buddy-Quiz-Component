import '../constants/app_strings.dart';

/// Sealed hierarchy of application errors.
/// All errors map to child-friendly messages via [userMessage].
sealed class AppError {
  const AppError();

  /// The child-friendly message to show in the UI.
  String get userMessage;
}

// ── TTS Errors ───────────────────────────────────────────────────────────────

final class TtsNotAvailableError extends AppError {
  const TtsNotAvailableError();

  @override
  String get userMessage => AppStrings.ttsNotAvailable;
}

final class TtsLanguageNotSupportedError extends AppError {
  const TtsLanguageNotSupportedError();

  @override
  String get userMessage => AppStrings.ttsLanguageNotSupported;
}

final class TtsTimeoutError extends AppError {
  const TtsTimeoutError();

  @override
  String get userMessage => AppStrings.ttsTakingTooLong;
}

final class TtsPlaybackError extends AppError {
  const TtsPlaybackError([this.details]);
  final String? details;

  @override
  String get userMessage => AppStrings.ttsGenericError;
}

final class TtsMaxRetriesError extends AppError {
  const TtsMaxRetriesError();

  @override
  String get userMessage => AppStrings.ttsMaxRetriesReached;
}

// ── Quiz Errors ───────────────────────────────────────────────────────────────

final class QuizDataMalformedError extends AppError {
  const QuizDataMalformedError([this.details]);
  final String? details;

  @override
  String get userMessage => AppStrings.quizNotReady;
}

final class QuizEmptyOptionsError extends AppError {
  const QuizEmptyOptionsError();

  @override
  String get userMessage => AppStrings.quizNotReady;
}

// ── Generic ───────────────────────────────────────────────────────────────────

final class UnknownError extends AppError {
  const UnknownError([this.cause]);
  final Object? cause;

  @override
  String get userMessage => AppStrings.unknownError;
}
