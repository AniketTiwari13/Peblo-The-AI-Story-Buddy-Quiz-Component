/// Abstract interface for text-to-speech functionality.
/// The presentation layer depends on this abstraction, NOT on flutter_tts directly.
/// This enables easy testing (mock) and future engine swaps.
abstract class TtsService {
  /// Initialises the TTS engine.
  /// Must be called before [speak].
  Future<void> initialize();

  /// Speaks the given [text].
  Future<void> speak(String text);

  /// Stops any current narration.
  Future<void> stop();

  /// Pauses the current narration.
  Future<void> pause();

  /// Resumes the paused narration.
  Future<void> resume();

  /// Sets up a completion callback.
  set onComplete(void Function() callback);

  /// Sets up an error callback.
  set onError(void Function(String message) callback);

  /// Sets up a warning callback (for non-fatal errors like fallback).
  set onWarning(void Function(String message)? callback);

  /// Sets up a start callback.
  set onStart(void Function() callback);

  /// Sets up a progress callback for word highlighting (emits word index).
  set onProgress(void Function(int wordIndex)? callback);

  /// Releases all resources. Call on widget dispose.
  Future<void> dispose();
}
