/// All possible states of the TTS engine.
enum TtsStatus {
  /// Engine is idle, not playing anything.
  idle,

  /// Engine is initializing / loading.
  loading,

  /// Engine is actively speaking.
  playing,

  /// Engine is paused.
  paused,

  /// Narration completed successfully.
  completed,

  /// Engine encountered an error.
  failed,
}

/// Immutable state for the TTS layer.
class TtsState {
  const TtsState({
    this.status = TtsStatus.idle,
    this.errorMessage,
    this.retryCount = 0,
    this.highlightedWordIndex,
  });

  final TtsStatus status;
  final String? errorMessage;
  final int retryCount;

  /// Index of the word token currently being spoken (null = none).
  final int? highlightedWordIndex;

  bool get isIdle => status == TtsStatus.idle;
  bool get isLoading => status == TtsStatus.loading;
  bool get isPlaying => status == TtsStatus.playing;
  bool get isPaused => status == TtsStatus.paused;
  bool get isCompleted => status == TtsStatus.completed;
  bool get isFailed => status == TtsStatus.failed;
  bool get canRetry => retryCount < 3;
  bool get isActive => isLoading || isPlaying || isPaused;

  TtsState copyWith({
    TtsStatus? status,
    String? errorMessage,
    int? retryCount,
    int? highlightedWordIndex,
    bool clearError = false,
    bool clearHighlight = false,
  }) =>
      TtsState(
        status: status ?? this.status,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
        retryCount: retryCount ?? this.retryCount,
        highlightedWordIndex: clearHighlight
            ? null
            : highlightedWordIndex ?? this.highlightedWordIndex,
      );

  @override
  String toString() =>
      'TtsState(status: $status, retryCount: $retryCount, error: $errorMessage)';
}
